# DuckTaper
If it walks like a video and quacks like a video... dump it to JSON

## What it really is
A console tool for scanning video files and dumping info in JSON format

## Features
* cache for preventing redundant mediainfo runs
* mediainfo output logging (optional)
* supported file types: mp4, mkv, avi, mpg, mpeg, wmv, mov

## Dumped info (basic)
* title
* size (bytes)
* mtime
* source (according to config file)
* subdir (if any)

## Dumped info (with mediainfo)
* width
* height
* bitrate (bytes/sec)
* duration (secs)
* framerate (fps)

## Env (running)
* Ruby 3.2
* Bundler 4

## Env (maintenance)
* Rake + minitest (test runs)
* Node 22 (release process)
* NPM 10 (release process)

## Setup
1. copy config file and modify to your needs
```bash
cp config.example.yml config.yml
```
2. install dependencies
```bash
bundle install
npm i
```

## Run
```bash
ruby ducktaper
```

## Skip mediainfo
```bash
ruby ducktaper --skip-mediainfo
```

## Skip checking locations
```bash
ruby ducktaper --skip-checking-locations
```

## Prevent cache usage
```bash
ruby ducktaper --skip-cache --log-mediainfo
```

## No cache, no mediainfo
```bash
ruby ducktaper --skip-cache --skip-checking-locations --skip-mediainfo
```

## Dry run (nothing will be written to disk)
```bash
ruby ducktaper --dry-run
```

## Release
```bash
npm run release
```

## Tests
```bash
bundle exec rake test
```

## Install deps
```bash
bundle install
```

## Update deps
```bash
bundle update
```

## Docs
download mediainfo: https://mediaarea.net/en/MediaInfo/Download
mediainfo file format: https://mediaarea.net/MediaConch/Documentation/DataFormat#structure-of-a-mediainfo-xml

## Complete reference
```bash
ruby ducktaper --help
```
```
Ducktaper
If it walks like a video and quacks like a video... dump it to JSON
Usage: ducktaper [options]  
        --skip-checking-locations    Do not check all locations existence before the scan
        --skip-mediainfo             Do not run mediainfo (dump will contain only basic info)
        --skip-cache                 Do not read/store metadata cache
        --log-mediainfo              Log mediainfo output for each video
        --dry-run                    Dry run, just do the scan, skip writing any data
    -c, --config CONFIG              Config file path (assuming ./config.yml if not provided)
```