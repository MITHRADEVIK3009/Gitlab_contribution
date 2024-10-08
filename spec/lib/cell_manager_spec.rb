# frozen_string_literal: true

RSpec.describe CellManager do
  include ShelloutHelper

  let(:cell_count) { 2 }
  let(:enabled) { true }

  subject { described_class.new }

  before do
    stub_gdk_yaml({
      'cells' => {
        'enabled' => enabled,
        'instance_count' => cell_count
      }
    })
    stub_no_color_env('true')
  end

  describe '.are_we_in_a_cell?' do
    let(:in_a_cell?) { false }
    let(:cell_count) { 0 }
    let(:enabled) { false }

    before do
      if in_a_cell?
        stub_gdk_yaml({
          'cells' => { 'port_offset' => 10_000 }
        })
      end
    end

    it { expect(described_class.are_we_in_a_cell?(config: GDK.config)).to be(in_a_cell?) }

    context 'in a cell' do
      let(:in_a_cell?) { true }

      it { expect(described_class.are_we_in_a_cell?(config: GDK.config)).to be(in_a_cell?) }
    end
  end

  shared_examples 'does nothing when cells disabled' do |method, args = []|
    context 'with cells disabled' do
      let(:enabled) { false }

      it 'does nothing' do
        expect_no_gdk_shellout
        expect(GDK::Output).not_to receive(:error)

        expect(subject.method(method).call(*args)).to be(true)
      end
    end

    context 'with no cell instances' do
      let(:cell_count) { 0 }

      it 'does nothing' do
        expect_no_gdk_shellout
        expect(GDK::Output).not_to receive(:error)

        expect(subject.method(method).call(*args)).to be(true)
      end
    end
  end

  shared_examples 'prints error when cell is not set up' do |method, args = []|
    let(:enabled) { true }
    let(:cell_count) { 1 }

    it 'prints an error to run "gdk cells up"', :hide_output do
      expect(Dir).to receive(:exist?).with("#{CellManager::CELL_ROOT}/cell-1").and_return(false)
      expect(GDK::Output).to receive(:error).with('Cell cell-1 doesn’t exist yet, run `gdk cells up` first.')
      expect(subject.method(method).call(*args)).to be(false)
    end
  end

  describe '#up' do
    it_behaves_like 'does nothing when cells disabled', 'up'

    # TODO
  end

  describe '#update' do
    it_behaves_like 'does nothing when cells disabled', 'update'
    it_behaves_like 'prints error when cell is not set up', 'update'

    context 'with cells enabled' do
      it 'updates every cell' do
        stub_cell_exists('cell-1')
        stub_cell_exists('cell-2')

        expect_gdk_cells_shellout('cell-1', 'update')
        expect_gdk_cells_shellout('cell-2', 'update')

        expect { subject.update }.to output(/Updating cell cell-1\n.*Updating cell cell-2/m).to_stdout
      end

      context 'when a cell does not exist' do
        it 'prints an error' do
          stub_cell_exists('cell-1')
          stub_cell_exists('cell-2', exists: false)

          expect_gdk_cells_shellout('cell-1', 'update')

          expect { subject.update }.to output(/Updating cell cell-1\n.*Updating cell cell-2/m).to_stdout.and output(/Cell cell-2 doesn’t exist yet, run `gdk cells up` first./).to_stderr
        end
      end

      context 'when the first update fails' do
        it 'skips subsequent updates' do
          stub_cell_exists('cell-1')
          stub_cell_exists('cell-2')

          expect_gdk_cells_shellout('cell-1', 'update', success: false)

          expect { subject.update }.to output(/Updating cell cell-1\n$/).to_stdout
        end
      end
    end
  end

  describe '#start' do
    it_behaves_like 'does nothing when cells disabled', 'start'
    it_behaves_like 'prints error when cell is not set up', 'start'

    context 'with cells enabled' do
      it 'starts every cell' do
        stub_cell_exists('cell-1')
        stub_cell_exists('cell-2')

        expect_gdk_cells_shellout('cell-1', 'start')
        expect_gdk_cells_shellout('cell-2', 'start')

        expect { subject.start }.to output("").to_stderr
      end
    end
  end

  describe '#stop' do
    it_behaves_like 'does nothing when cells disabled', 'stop'
    it_behaves_like 'prints error when cell is not set up', 'stop'

    context 'with cells enabled' do
      it 'stops every cell' do
        stub_cell_exists('cell-1')
        stub_cell_exists('cell-2')

        expect_gdk_cells_shellout('cell-1', 'stop')
        expect_gdk_cells_shellout('cell-2', 'stop')

        expect { subject.stop }.to output("").to_stderr
      end
    end
  end

  describe '#restart' do
    it_behaves_like 'does nothing when cells disabled', 'restart'
    it_behaves_like 'prints error when cell is not set up', 'restart'

    context 'with cells enabled' do
      it 'restarts every cell' do
        stub_cell_exists('cell-1')
        stub_cell_exists('cell-2')

        expect_gdk_cells_shellout('cell-1', 'restart')
        expect_gdk_cells_shellout('cell-2', 'restart')

        expect { subject.restart }.to output("").to_stderr
      end
    end
  end

  describe '#status' do
    it_behaves_like 'does nothing when cells disabled', 'status'

    context 'with cells enabled' do
      it 'prints the status for every cell' do
        stub_cell_exists('cell-1')
        stub_cell_exists('cell-2')

        expect_gdk_cells_shellout('cell-1', 'status')
        expect_gdk_cells_shellout('cell-2', 'status')

        expect { subject.status }.to output("cell-1\ncell-2\n").to_stdout
      end
    end
  end

  describe '#run_in_cell' do
    context 'with cells disabled' do
      let(:enabled) { false }

      it 'does nothing' do
        expect_no_gdk_shellout
        expect(GDK::Output).not_to receive(:error)

        subject.run_in_cell('cell-1', %w[config list])
      end
    end

    context 'with no cell instances' do
      let(:cell_count) { 0 }

      it 'prints an error' do
        expect_no_gdk_shellout

        expect { subject.run_in_cell('cell-1', %w[config list]) }.to output(
          %r{Cell cell-1 not found. Check doc/howto/cells.md on how to add local cell instances.}
        ).to_stderr
      end
    end

    context 'with cells enabled' do
      context 'with an unknown cell' do
        it 'prints an error' do
          stub_cell_exists('cell-2', exists: false)

          expect_no_gdk_shellout

          expect { subject.run_in_cell('my-cell', %w[config list]) }.to output(
            /Cell my-cell not found. Found: cell-1, cell-2./
          ).to_stderr
        end
      end

      context 'when the cell is not set up yet' do
        it 'prints an error' do
          stub_cell_exists('cell-2', exists: false)
          expect_no_gdk_shellout

          expect { subject.run_in_cell('cell-2', %w[config list]) }.to output(
            /Cell cell-2 doesn’t exist yet, run `gdk cells up` first./
          ).to_stderr
        end
      end

      it 'runs a command in the cell' do
        stub_cell_exists('cell-2')
        expect_gdk_cells_shellout('cell-2', "config list")

        subject.run_in_cell('cell-2', %w[config list])
      end
    end
  end

  describe '#get_config_for' do
    context 'with there is no cell' do
      it 'returns nil' do
        expect(subject.get_config_for('cell-1')).to be_nil
      end
    end

    context 'when there is a cell' do
      let(:cell_name) { 'cell-1' }
      let(:yml_path) { Pathname.new(cell_dir(cell_name)).join('gdk.yml') }
      let(:yaml_content) { { 'hostname' => "#{cell_name}.test" } }

      before do
        allow_any_instance_of(Pathname).to receive(:join).with('gdk.yml').and_return(yml_path)
        allow(yml_path).to receive_messages(exist?: true, read: yaml_content.to_yaml)
        allow(YAML).to receive(:safe_load).and_call_original
      end

      it 'returns valid configuration' do
        stub_cell_exists(cell_name)

        config = subject.get_config_for({ 'name' => cell_name })
        expect(config).to be_an_instance_of(GDK::Config)
        expect(config.hostname).to eq('cell-1.test')
      end
    end
  end

  private

  def stub_cell_exists(cell_name, exists: true)
    allow(Dir).to receive(:exist?).with(cell_dir(cell_name)).and_return(exists)
  end

  def expect_gdk_cells_shellout(cell_name, arg_str, quiet: false, success: true)
    shellout_double = gdk_shellout_double(success?: success)

    expect_gdk_shellout_command("gdk #{arg_str};", chdir: "#{CellManager::GDK_ROOT}/gitlab-cells/#{cell_name}").and_return(shellout_double)
    expect(shellout_double).to receive(:execute).with(display_output: !quiet).and_return(true)
  end

  def cell_dir(cell_name)
    "#{CellManager::GDK_ROOT}/gitlab-cells/#{cell_name}"
  end
end
