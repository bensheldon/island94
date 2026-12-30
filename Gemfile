# frozen_string_literal: true
source "https://rubygems.org"
ruby File.read(File.join(File.dirname(__FILE__), ".ruby-version")).strip

gem "activesupport"
gem "csv"

gem "parklife"
gem "parklife-rails"
gem "rails", "~> 8.1.1"

gem "bootsnap", require: false
gem "bootstrap"
gem "front_matter_parser"
gem "informers", require: false # on-device embeddings for related content
gem "kramdown"
gem "kramdown-parser-gfm"
gem "metainspector", "~> 6.0" # for fetching bookmarks
gem "numo-narray-alt", require: "numo/narray" # vector math for related content
gem "puma"
gem "rake"
gem "rouge"
gem "sassc-rails"
gem "sprockets-rails"
gem "tokenizers", github: "ankane/tokenizers-ruby", ref: "1e8b4e064c" # used by informers; 0.7.0 doesn't compile on Ruby 4.1, switch back to a release once 0.7.1 is out
gem "turbo-rails", "~> 2.0"
gem "vernier"
gem "vite_plugin_legacy"
gem "vite_rails"

group :development, :test do
  gem "capybara"
  gem "cuprite"
  gem "erb_lint", require: false
  gem "herb", require: false
  gem "mdl", require: false
  gem "rspec-rails"
  gem "rubocop-capybara", require: false
  gem "rubocop-factory_bot", require: false
  gem "rubocop-performance", require: false
  gem "rubocop-rails", require: false
  gem "rubocop-rake", require: false
  gem "rubocop-rspec", require: false
  gem "rubocop-rspec_rails", require: false
end

# Upgrade past dependency limits that are stricter than what the parent gem needs.
# An override replaces every gem's requirement on its target, so remove each one once its parent allows the new version.
override "diff-lcs", version: "~> 2.0" # until rspec 4: rspec-expectations and rspec-mocks 3.13 require < 2.0
override "dry-cli", version: "~> 2.0" # until vite_ruby allows it: 3.11.1 requires < 2
override "marcel", version: "~> 2.0" # until Rails 8.2: activestorage 8.1 requires ~> 1.0
override "nokogiri", version: "~> 1.20" # until metainspector allows it: 6.0.1 requires ~> 1.19.5
