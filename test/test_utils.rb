#!/usr/bin/env ruby
require 'minitest/autorun'
require 'json'
require_relative '../lib/utils'

class TestUtils < Minitest::Test
  FORMAT_FILE_SIZE_CASES = [
    [0,                      '0'],
    [512 * 1024,             '0'],       # under 1 MB rounds down to 0
    [1024 ** 2,              '1'],       # exactly 1 MB
    [1024 ** 2 - 1,          '0'],       # 1 byte under 1 MB
    [512 * 1024 ** 2,        '512'],
    [1024 * 1024 ** 2,       '1 024'],   # thousands separator
    [10 * 1024 * 1024 ** 2,  '10 240'],
    [1000 * 1024 ** 2,       '1 000'],   # separator at exactly 1000
  ]

  FORMAT_DURATION_CASES = [
    [0,     '00:00:00'],
    [1,     '00:00:01'],   # single second
    [59,    '00:00:59'],   # last second before a minute
    [60,    '00:01:00'],   # exactly one minute
    [45,    '00:00:45'],
    [205,   '00:03:25'],
    [3599,  '00:59:59'],   # last second before an hour
    [3600,  '01:00:00'],   # exactly one hour
    [5415,  '01:30:15'],
    [86399, '23:59:59'],   # last second of a day
    [86400, '24:00:00'],   # exactly 24 hours
    [90000, '25:00:00'],   # over 24 hours
    [6873,  '01:54:33'],   # typical movie length
  ]

  GET_VIDEO_TITLE_CASES = [
    ['2017-07-09 - Tom Jerry', 'C1',  true, 'C1 - 2017-07-09 - Tom Jerry'],
    ['2017-07-09 - Tom Jerry', 'C1',  false, '2017-07-09 - Tom Jerry'],
    ['2020-01-01 - Some Title',     'C2',  true, 'C2 - 2020-01-01 - Some Title'],
    ['2021-06-15 - Film Name',      'C3', true, 'C3 - 2021-06-15 - Film Name'],
    ["2013-10-01 - Tom's revenge", 'C4', true, "C4 - 2013-10-01 - Tom's revenge"],
    ['Film! Great.',                'ZZ',  true, 'ZZ - Film! Great.'],
    ["Tom\u2019s Film",         'YY',  true, "YY - Tom\u2019s Film"],
  ]

  VALID_FILENAME_CASES = [
    ['2017-07-09 - Some Title',              true],
    ['2023-12-31',                           true],   # date only
    ['2021-06-15 - Title - extra abc12345',  true],   # extra content after date
    ['2000-01-01',                           true],
    ['Some Title Without Date',              false],
    ['07-09-2017 - Some Title',              false],   # wrong date order
    ['',                                     false],   # empty
    ['2017-07 - Incomplete Date',            false],   # missing day
    ['17-07-09 - Short Year',               false],   # 2-digit year
    ['abcd-ef-gh - Letters',                false],   # non-numeric date parts
  ]

  FORMAT_FILE_SIZE_CASES.each do |bytes, expected|
    define_method("test_format_file_size_#{bytes}") do
      assert_equal expected, Utils.format_file_size(bytes)
    end
  end

  FORMAT_DURATION_CASES.each do |secs, expected|
    define_method("test_format_duration_#{secs}s") do
      assert_equal expected, Utils.format_duration(secs)
    end
  end

  GET_VIDEO_TITLE_CASES.each do |base_name, cat, prepend_loc_to_title, expected|
    define_method("test_get_video_title_#{cat}") do
      assert_equal expected, Utils.get_video_title(base_name, cat, prepend_loc_to_title)
    end
  end

  def test_get_video_title_round_trips_through_json
    title = Utils.get_video_title("2020-01-01 - Tom & Jerry's \u2019great\u2019 film!", 'XX', true)
    round = JSON.parse(JSON.generate([{ title: title }]), symbolize_names: true).first[:title]
    assert_equal title, round
  end

  VALID_FILENAME_CASES.each do |filename, valid|
    safe_name = filename.gsub(/\W+/, '_').gsub(/^_|_$/, '')
    define_method("test_is_valid_video_filename_#{safe_name.empty? ? 'empty' : safe_name}") do
      if valid
        assert Utils.is_valid_video_filename(filename)
      else
        refute Utils.is_valid_video_filename(filename)
      end
    end
  end
end
