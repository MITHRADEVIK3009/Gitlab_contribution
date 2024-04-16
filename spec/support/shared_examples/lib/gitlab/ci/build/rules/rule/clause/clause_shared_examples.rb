# frozen_string_literal: true

RSpec.shared_examples 'a glob matching rule' do
  using RSpec::Parameterized::TableSyntax

  where(:case_name, :globs, :files, :satisfied) do
    'exact top-level match'      | ['Dockerfile']               | { 'Dockerfile' => '', 'Gemfile' => '' }            | true
    'exact top-level no match'   | ['Dockerfile']               | { 'Gemfile' => '' }                                | false
    'pattern top-level match'    | ['Docker*']                  | { 'Dockerfile' => '', 'Gemfile' => '' }            | true
    'pattern top-level no match' | ['Docker*']                  | { 'Gemfile' => '' }                                | false
    'exact nested match'         | ['project/build.properties'] | { 'project/build.properties' => '' }               | true
    'exact nested no match'      | ['project/build.properties'] | { 'project/README.md' => '' }                      | false
    'pattern nested match'       | ['src/**/*.go']              | { 'src/gitlab.com/goproject/goproject.go' => '' }  | true
    'pattern nested no match'    | ['src/**/*.go']              | { 'src/gitlab.com/goproject/README.md' => '' }     | false
    'ext top-level match'        | ['*.go']                     | { 'main.go' => '', 'cmd/goproject/main.go' => '' } | true
    'multi ext nested match'     | ['**/*.so.1']                | { 'lib/lib64/lib.so.1' => '' }                     | true
    'ext nested no match'        | ['*.go']                     | { 'cmd/goproject/main.go' => '' }                  | false
    'ext slash no match'         | ['/*.go']                    | { 'main.go' => '', 'cmd/goproject/main.go' => '' } | false
    'dir with dot match'         | ['**/*.xcodeproj/*']         | { 'a.xcodeproj/x.pbxproj' => '' } | true
    'dir with dot no match'      | ['**/*.xcodeproj/*']         | { 'main/x.pbxproj' => '' } | false
    'top dir with dot match'     | ['*.xcodeproj/*']            | { 'a.xcodeproj/x.pbxproj' => '' } | true
    'top dir with dot no match'  | ['*.xcodeproj/*']            | { 'main/x.pbxproj' => '' } | false
    'ext with glob match 1'      | ['**/*.y*ml']                | { 'hello/world.yml' => '' } | true
    'ext with glob match 2'      | ['**/*.y*ml']                | { 'hello/world.yaml' => '' } | true
  end

  with_them do
    it { is_expected.to eq(satisfied) }
  end
end


# frozen_string_literal: true

RSpec.shared_examples 'a glob not matching rule' do
  using RSpec::Parameterized::TableSyntax

  where(:case_name, :globs, :files, :satisfied) do
    'exact top-level match'      | ['Dockerfile']               | { 'Dockerfile' => '', 'Gemfile' => '' }            | false
    'exact top-level no match'   | ['Dockerfile']               | { 'Gemfile' => '' }                                | true
    'pattern top-level match'    | ['Docker*']                  | { 'Dockerfile' => '', 'Gemfile' => '' }            | false
    'pattern top-level no match' | ['Docker*']                  | { 'Gemfile' => '' }                                | true
    'exact nested match'         | ['project/build.properties'] | { 'project/build.properties' => '' }               | false
    'exact nested no match'      | ['project/build.properties'] | { 'project/README.md' => '' }                      | true
    'pattern nested match'       | ['src/**/*.go']              | { 'src/gitlab.com/goproject/goproject.go' => '' }  | false
    'pattern nested no match'    | ['src/**/*.go']              | { 'src/gitlab.com/goproject/README.md' => '' }     | true
    'ext top-level match'        | ['*.go']                     | { 'main.go' => '', 'cmd/goproject/main.go' => '' } | false
    'multi ext nested match'     | ['**/*.so.1']                | { 'lib/lib64/lib.so.1' => '' }                     | false
    'ext nested no match'        | ['*.go']                     | { 'cmd/goproject/main.go' => '' }                  | true
    'ext slash no match'         | ['/*.go']                    | { 'main.go' => '', 'cmd/goproject/main.go' => '' } | true
    'dir with dot match'         | ['**/*.xcodeproj/*']         | { 'a.xcodeproj/x.pbxproj' => '' } | false
    'dir with dot no match'      | ['**/*.xcodeproj/*']         | { 'main/x.pbxproj' => '' } | true
    'top dir with dot match'     | ['*.xcodeproj/*']            | { 'a.xcodeproj/x.pbxproj' => '' } | false
    'top dir with dot no match'  | ['*.xcodeproj/*']            | { 'main/x.pbxproj' => '' } | true
    'ext with glob match 1'      | ['**/*.y*ml']                | { 'hello/world.yml' => '' } | false
    'ext with glob match 2'      | ['**/*.y*ml']                | { 'hello/world.yaml' => '' } | false
  end

  with_them do
    it { is_expected.to eq(satisfied) }
  end
end
