# frozen_string_literal: true

require_relative "lib/token_gate/version"

Gem::Specification.new do |spec|
  spec.name = "token_gate"
  spec.version = TokenGate::VERSION
  spec.authors = ["Ajaya Agrawalla"]
  spec.email = ["ajaya@clearstack.io"]

  spec.summary = "Lightweight bearer token authentication for Rails APIs"
  spec.description = "Machine-to-machine API token management for Rails. " \
                     "Tokens are hashed with SHA256 and stored in your database. " \
                     "No JWT, no OAuth — just simple, revocable bearer tokens."
  spec.homepage = "https://github.com/clearstackio/token_gate"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      f.start_with?(*%w[bin/ test/ spec/ .git .ruby-lsp]) ||
        f.match?(/\A(Gemfile|\.gitignore|CLAUDE\.md)/)
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "rails", ">= 7.0"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "sqlite3"
end
