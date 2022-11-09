# frozen_string_literal: true

RSpec.shared_examples 'ci_cd_settings delegation' do
  let(:exclude_attributes) { [] }

  context 'when ci_cd_settings is destroyed but project is not' do
    it 'allows methods delegated to ci_cd_settings to be nil', :aggregate_failures do
      def delegates(fromobj, tosym)
        # Get map of delegated methods.

        # Rails doesn't maintain a table of delegated methods, so it needs to be
        # reconstructed by parsing methods source.
        regex = /^\s*delegate .*to: \s*:#{tosym}.*/mx

        delegated = {}
        fromobj.methods.each do |symname|
          method = fromobj.method(symname)
          next unless method.source_location

          next unless method.source.match?(regex)

          name = symname.to_s
          # Example for `Project.last.method("ci_opt_in_jwt").source``
          # "  delegate :opt_in_jwt, :opt_in_jwt=, to: :ci_cd_settings, prefix: :ci, allow_nil: true\n"
          prefix_match = method.source.match /prefix: \s+ :(\w+)/mx
          delegated[name] =
            if prefix_match
              name.delete_prefix("#{prefix_match[1]}_")
            else
              name
            end
        end
        delegated
      end

      delegated = delegates(project, :ci_cd_settings)
      puts delegated
      puts delegated.length

      attributes = project.ci_cd_settings.attributes.keys - %w(id project_id) - exclude_attributes

      expect(delegated.keys).to match_array(attributes_with_prefix.keys)

      expect(attributes).to match_array(attributes_with_prefix.keys)

      project.ci_cd_settings.destroy!
      project.reload
      attributes_with_prefix.each do |attr, prefix|
        method = "#{prefix}#{attr}"
        expect(project.send(method)).to be_nil, "#{attr} was not nil"
      end
    end
  end
end

RSpec.shared_examples 'a ci_cd_settings predicate method' do |prefix: '', default: false|
  using RSpec::Parameterized::TableSyntax

  context 'when ci_cd_settings is nil' do
    before do
      allow(project).to receive(:ci_cd_settings).and_return(nil)
    end

    it 'returns false' do
      expect(project.send("#{prefix}#{delegated_method}")).to be(default)
    end
  end

  context 'when ci_cd_settings is not nil' do
    where(:delegated_method_return, :subject_return) do
      true  | true
      false | false
    end

    with_them do
      let(:ci_cd_settings_double) { double('ProjectCiCdSetting') }

      before do
        allow(project).to receive(:ci_cd_settings).and_return(ci_cd_settings_double)
        allow(ci_cd_settings_double).to receive(delegated_method).and_return(delegated_method_return)
      end

      it 'returns the expected boolean value' do
        expect(project.send("#{prefix}#{delegated_method}")).to be(subject_return)
      end
    end
  end
end
