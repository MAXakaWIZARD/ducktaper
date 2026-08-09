class Utils
  def self.format_file_size(size_in_bytes)
    size_in_mbytes = size_in_bytes.div(1024**2)
    # 1048576 => 1 048 576
    size_in_mbytes.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1 ').reverse
  end

  def self.format_duration(duration_in_secs)
    hours = duration_in_secs.div(60 * 60)
    mins = (duration_in_secs - hours * 60 * 60).div(60)
    secs = duration_in_secs - hours * 60 * 60 - mins * 60

    sprintf(
      '%02d:%02d:%02d',
      hours,
      mins,
      secs,
    )
  end

  def self.get_video_title(base_name, cat, prepend_loc_to_title)
    if prepend_loc_to_title
      return "#{cat} - #{base_name}"
    end

    base_name
  end

  def self.is_valid_video_filename(base_name)
    base_name.match(/\A\d{4}-\d{2}-\d{2}(.*)\z/)
  end
end