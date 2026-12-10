source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '~> 3.3.0'

gem 'json', '~> 2.7'
gem 'stripe'
gem 'mini_magick'
gem 'ranked-model'
gem 'dotenv-rails', '~> 3.1'
gem 'geocoder'
gem 'fog-aws'
gem 'faraday', '~> 2.12'
gem 'carrierwave', '~> 3.0'
gem 'devise', '>= 4.9.4'
gem 'sprockets-rails', require: 'sprockets/railtie'
gem 'dartsass-sprockets'
gem 'bootstrap', '~> 5.3.1'
gem 'jquery-rails'

gem 'rails', '~> 8.0.0'
gem 'pg', '~> 1.5'
gem 'puma', '~> 7.2', '>= 7.2.3'
gem 'turbolinks', '~> 5'
gem 'jbuilder', '~> 2.12'
gem 'bootsnap', '>= 1.18.0', require: false

group :development, :test do
  gem 'rspec-rails', '~> 8.0'
  gem 'factory_bot_rails'
  gem 'debug', platforms: %i[mri windows]
  gem 'brakeman', require: false
  gem 'bundler-audit', require: false
end

group :development do
  gem 'web-console', '>= 3.3.0'
  gem 'listen', '~> 3.9'
end

group :test do
  gem 'capybara', '>= 2.15'
  gem 'selenium-webdriver'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]
