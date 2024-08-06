# frozen_string_literal: true

RSpec.describe GDK::Command::Cells do
  let(:args) { [] }

  subject(:run) { described_class.new.run(args) }

  before do
    stub_gdk_yaml({})
  end

  shared_examples 'prints usage' do
    it 'aborts execution and returns usage instructions' do
      expect { run }.to raise_error(SystemExit).and output(/WARNING.+ Usage:/).to_stderr
    end
  end

  context 'with no extra argument' do
    it_behaves_like 'prints usage'
  end

  context 'with invalid extra arguments' do
    let(:args) { %w[woof] }

    it_behaves_like 'prints usage'
  end

  %w[up start stop restart status update].each do |command|
    context "'#{command}' sub-command" do
      let(:args) { [command] }

      it "runs CellManager##{command}" do
        expect_any_instance_of(CellManager).to receive(command.to_sym)

        expect { run }.not_to raise_error
      end
    end
  end

  context 'run in cell sub-command' do
    let(:args) { %w[cell-1 config get cells.enabled] }
    let(:cell_exist) { true }

    before do
      allow_any_instance_of(CellManager).to receive(:cell_exist?).with('cell-1').and_return(cell_exist)
    end

    it 'runs CellManager#run_in_cell' do
      expect_any_instance_of(CellManager).to receive(:run_in_cell).with('cell-1', args.drop(1))

      expect { run }.not_to raise_error
    end

    context 'when the cell does not exist' do
      let(:cell_exist) { false }

      it_behaves_like 'prints usage'
    end
  end
end
