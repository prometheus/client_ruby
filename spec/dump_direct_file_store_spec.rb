require 'open3'
require 'tmpdir'
require 'rbconfig'
require 'prometheus/client/data_stores/direct_file_store'

describe 'DirectFileStore dump script' do
  it 'prints decoded labels and values without changing the file' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'metric_requests___123.bin')
      dict = Prometheus::Client::DataStores::DirectFileStore::FileMappedDict.new(path)
      dict.write_value('route=%2Ffoo+bar', 2.5)
      dict.write_value('', 7.0)
      dict.close
      before = File.binread(path)

      script = File.expand_path('../tools/dump_direct_file_store.rb', __dir__)
      output, error, status = Open3.capture3(RbConfig.ruby, script, path)

      expect(status.success?).to be(true), error
      expect(output).to include(path, '{} value=7.0 timestamp=')
      expect(output).to match(/\{"route"\s*=>\s*"\/foo bar"\} value=2\.5 timestamp=/)
      expect(File.binread(path)).to eq(before)
    end
  end

  it 'rejects a missing filename' do
    script = File.expand_path('../tools/dump_direct_file_store.rb', __dir__)
    _, error, status = Open3.capture3(RbConfig.ruby, script)
    expect(status.success?).to be(false)
    expect(error).to include('Usage:')
  end
end
