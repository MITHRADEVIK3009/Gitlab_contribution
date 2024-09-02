# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::Command::Evaluate do
  describe '#run' do
    it 'prompts for dataset name and runs the evaluation script' do
      dataset_name = 'duo_chat_questions_0shot'
      project_path = '/home/git/gdk/gitlab-eli5'

      allow(GDK::Output).to receive(:prompt).and_return(dataset_name)
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with("#{project_path}/README.md").and_return(true)

      shellout_double = instance_double(GDK::Shellout, execute: true, success?: true)
      expect(GDK::Shellout).to receive(:new).with("poetry run python evaluation_scripts/chat/evaluate.py --dataset #{dataset_name}", chdir: project_path).and_return(shellout_double)

      subject.run(%w[chat])
    end
  end
end
