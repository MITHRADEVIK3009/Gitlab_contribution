# frozen_string_literal: true

RSpec.describe GDK::Diagnostic::DiskSpace do
  subject(:diagnostic) { described_class.new }

  let(:gb) { 1000 * 1000 * 1000 }
  let(:available_disk_space) { 200 * gb }

  before do
    # doesn't really matter what we pick for block_size.
    # it's 4096 on APFS but then we round badly.
    block_size = 1000
    stat = instance_double(Sys::Filesystem::Stat, block_size: block_size, blocks_available: available_disk_space / block_size)
    allow(Sys::Filesystem).to receive(:stat).and_return(stat)
  end

  it 'passes by default' do
    expect(diagnostic.success?).to be(true)
  end

  context 'when not enough disk space is available' do
    let(:available_disk_space) { 5 * gb }

    it 'reports a warning' do
      expect(diagnostic.success?).to be(false)
      expect(diagnostic.detail).to eq <<~MESSAGE
        You only have 5 GB available on the disk where GDK is installed.

        We recommend that you keep 15 GB available for GDK to work optimally.
      MESSAGE
    end
  end
end
