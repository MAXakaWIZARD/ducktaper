#!/usr/bin/env ruby
require 'minitest/autorun'
require 'fileutils'
require 'json'
require 'nokogiri'
require 'stringio'
require_relative '../lib/movie_scanner'

TMP_DIR = File.expand_path('tmp', __dir__)

def capture_output
  original = $stdout
  $stdout = StringIO.new
  result = yield
  [$stdout.string, result]
ensure
  $stdout = original
end

SAMPLE_CONFIG = {
  'export_dir' => nil, # set per test using tmpdir
  'sources' => {
    'test_source' => {
      'export_file_prefix' => 'movies_test_',
      'locations' => {}
    }
  }
}

SAMPLE_XML = File.read(File.expand_path('mediainfo.xml', __dir__))

MALFORMED_XML = '<not valid xml'

MISSING_VIDEO_TRACK_XML = <<~XML
  <?xml version="1.0" encoding="UTF-8"?>
  <MediaInfo xmlns="https://mediaarea.net/mediainfo" version="2.0">
    <media ref="file.mp4">
      <track type="General"><Duration>100</Duration></track>
    </media>
  </MediaInfo>
XML

class TestGetCacheKey < Minitest::Test
  GET_CACHE_KEY_CASES = [
    ['C1 - 2017-07-09 - Some Title', 1234567, 'C1 - 2017-07-09 - Some Title_1234567'],
    ['C2 - 2020-01-01 - Film',       0,       'C2 - 2020-01-01 - Film_0'],
    ['',                             999,     '_999'],
  ]

  def setup
    config = SAMPLE_CONFIG.merge('export_dir' => TMP_DIR)
    @scanner = MovieScanner.new(config)
  end

  GET_CACHE_KEY_CASES.each do |title, size, expected|
    define_method("test_get_cache_key_#{title.gsub(/\W+/, '_')}_#{size}") do
      assert_equal expected, @scanner.get_cache_key(title, size)
    end
  end
end


class TestParseMediaInfo < Minitest::Test
  def setup
    config = SAMPLE_CONFIG.merge('export_dir' => TMP_DIR)
    @scanner = MovieScanner.new(config)
  end

  def test_parses_valid_xml
    result = @scanner.parse_media_info(SAMPLE_XML)
    assert_equal 1920,     result[:width]
    assert_equal 1080,     result[:height]
    assert_equal 12000000, result[:bitrate]
    assert_equal 2477,     result[:duration]  # 2476.700 rounded
    assert_equal 30,       result[:framerate] # 30.000 ceiled
  end

  def test_returns_zeros_for_malformed_xml
    output, result = capture_output { @scanner.parse_media_info(MALFORMED_XML) }
    assert_equal({ width: 0, height: 0, bitrate: 0, duration: 0, framerate: 0 }, result)
    assert_match(/MediaInfo parse error/, output)
  end

  def test_returns_zeros_when_no_video_track
    output, result = capture_output { @scanner.parse_media_info(MISSING_VIDEO_TRACK_XML) }
    assert_equal({ width: 0, height: 0, bitrate: 0, duration: 0, framerate: 0 }, result)
    assert_match(/MediaInfo parse error/, output)
  end
end

class TestSaveAndLoadCache < Minitest::Test
  def setup
    FileUtils.mkdir_p(TMP_DIR)
    config = SAMPLE_CONFIG.merge('export_dir' => TMP_DIR)
    @scanner = MovieScanner.new(config)
  end

  def teardown
    FileUtils.rm_rf(TMP_DIR)
  end

  def sample_videos
    [
      { title: 'C1 - 2017-07-09 - Film One', size: 1_000_000, duration: 3600 },
      { title: 'C2 - 2020-01-01 - Film Two', size: 2_000_000, duration: 5400 },
    ]
  end

  def test_save_creates_export_file
    @scanner.save('test_source', sample_videos)
    files = Dir.glob("#{TMP_DIR}/movies_test_*.json") - ["#{TMP_DIR}/movies_test_cache.json"]
    assert_equal 1, files.length
  end

  def test_save_creates_cache_file
    @scanner.save('test_source', sample_videos)
    assert File.exist?("#{TMP_DIR}/movies_test_cache.json")
  end

  def test_load_cache_returns_empty_when_no_file
    cache = @scanner.load_cache('test_source')
    assert_empty cache
  end

  def test_save_and_load_cache_round_trip
    @scanner.save('test_source', sample_videos)
    cache = @scanner.load_cache('test_source')

    assert_equal 2, cache.length

    key = @scanner.get_cache_key('C1 - 2017-07-09 - Film One', 1_000_000)
    assert cache.key?(key)
    assert_equal 3600, cache[key][:duration]
  end

  def test_load_cache_keys_by_title_and_size
    @scanner.save('test_source', sample_videos)
    cache = @scanner.load_cache('test_source')

    key1 = @scanner.get_cache_key('C1 - 2017-07-09 - Film One', 1_000_000)
    key2 = @scanner.get_cache_key('C2 - 2020-01-01 - Film Two', 2_000_000)

    assert cache.key?(key1)
    assert cache.key?(key2)
  end
end
