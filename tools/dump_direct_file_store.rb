#!/usr/bin/env ruby

require_relative '../lib/prometheus/client/data_stores/direct_file_store'

if ARGV.empty?
  warn "Usage: ruby #{$PROGRAM_NAME} FILE [FILE ...]"
  exit 1
end

ARGV.each do |path|
  puts path
  store = Prometheus::Client::DataStores::DirectFileStore::FileMappedDict.new(path, true)
  begin
    store.all_values.each do |key, value, timestamp|
      labels = URI.decode_www_form(key).to_h
      puts "#{labels.inspect} value=#{value} timestamp=#{timestamp}"
    end
  ensure
    store.close
  end
end
