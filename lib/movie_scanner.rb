require 'nokogiri'

class MovieScanner
  def initialize(config)
    @config = config
  end

  def scan_dir(dir)
    Dir.glob(dir + '/**/*.{mp4,mkv,avi,mpg,mpeg,wmv,mov}')
  end

  def parse_media_info(raw_xml)
    info = {
        width: 0,
        height: 0,
        bitrate: 0,
        duration: 0,
        framerate: 0,
    }

    begin
      doc = Nokogiri::XML(raw_xml)
      doc.remove_namespaces!
      video = doc.css("track[type=Video]").first

      info = {
          width: video.css('Width').text.to_i,
          height: video.css('Height').text.to_i,
          bitrate: video.css('BitRate').text.to_i,
          duration: video.css('Duration').text.to_f.ceil,
          framerate: video.css('FrameRate').text.to_f.ceil,
      }
    rescue => e
      puts "MediaInfo parse error: #{e.message}"
    end

    info
  end

  def get_export_file_path(source)
    sprintf(
        '%s/%s%s.json',
        @config['export_dir'],
        @config['sources'][source]['export_file_prefix'],
        Time.now.strftime('%Y_%m_%d_%H_%M')
    )
  end

  def get_cache_file_path(source)
    sprintf(
        '%s/%scache.json',
        @config['export_dir'],
        @config['sources'][source]['export_file_prefix']
    )
  end

  def get_cache_key(video_title, file_size)
    "#{video_title}_#{file_size}"
  end

  def save(source, videos, skip_cache: false)
    json_data = JSON.pretty_generate(videos)

    File.write(get_export_file_path(source), json_data)
    File.write(get_cache_file_path(source), json_data) unless skip_cache
  end

  def load_cache(source)
    cache_path = get_cache_file_path(source)
    cache = {}
    if File.exist?(cache_path)
      raw_cache = JSON.parse(File.read(cache_path), {symbolize_names: true})
      raw_cache.each do |cache_item|
        cache_key = get_cache_key(cache_item[:title], cache_item[:size])
        cache[cache_key] = cache_item
      end
    end

    cache
  end
end