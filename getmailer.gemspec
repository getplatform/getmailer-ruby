# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "getmailer"
  spec.version       = "1.0.0"
  spec.authors       = ["GetMailer"]
  spec.email         = ["support@getmailer.dev"]

  spec.summary       = "Ruby SDK for GetMailer ESP"
  spec.description   = "Official Ruby client library for the GetMailer email service platform"
  spec.homepage      = "https://github.com/getplatform/getmailer-ruby"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/getplatform/getmailer-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/getplatform/getmailer-ruby/blob/main/CHANGELOG.md"

  spec.files = Dir["lib/**/*", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 1.0", "< 3.0"
  spec.add_dependency "faraday-retry", "~> 2.0"

  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "webmock", "~> 3.0"
  spec.add_development_dependency "rubocop", "~> 1.0"
end
