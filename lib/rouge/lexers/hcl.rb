    # frozen_string_literal: true

    module Rouge
    module Lexers
        class HCL < RegexLexer
        title "HCL"
        desc "HashiCorp Configuration Language (terraform, .tf, .tfvars)"
        tag 'hcl'
        filenames '*.tf', '*.tfvars'

        state :root do
            rule %r/\s+/, Text
            rule %r/#.*$/, Comment::Single
            rule %r/".*?"/, Str
            rule %r/\b(true|false|null)\b/, Name::Constant
            rule %r/[{}\[\](),.=]/, Punctuation
            rule %r/\b(resource|variable|provider|output|module|terraform|backend|locals|data)\b/, Keyword
            rule %r/[0-9]+/, Num
            rule %r/[a-zA-Z_][a-zA-Z0-9_-]*/, Name
        end
        end
    end
    end
