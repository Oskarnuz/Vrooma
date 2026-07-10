# frozen_string_literal: true

source 'https://rubygems.org'

ruby '3.3.0'

gem 'rails', '~> 7.2.2.1'
gem 'sprockets-rails'
gem 'pg'
gem 'puma', '>= 5.0'
gem 'jsbundling-rails'
gem 'turbo-rails'
gem 'stimulus-rails'
gem 'cssbundling-rails'
gem 'jbuilder'
gem 'tzinfo-data', platforms: %i[windows jruby]
gem 'bootsnap', require: false
gem 'image_processing', '~> 1.2'

# Auth & Authorization
gem 'devise'
gem 'pundit'

# Payments
gem 'stripe', '~> 12.0'

# Forms
gem 'simple_form'

# Pagination
gem 'pagy', '~> 43.6'

# SEO-friendly URLs
gem 'friendly_id', '~> 5.5'

# Storage
gem 'aws-sdk-s3', require: false

# Utils
gem 'bcrypt', '~> 3.1.7'
gem 'dotenv-rails'
gem 'faker'
gem 'annotate'

group :development, :test do
  gem 'debug', platforms: %i[mri windows], require: 'debug/prelude'
  gem 'brakeman', require: false
  gem 'rubocop-rails-omakase', require: false
  gem 'factory_bot_rails'
end

group :development do
  gem 'web-console'
  gem 'letter_opener'
end

group :test do
  gem 'capybara'
  gem 'selenium-webdriver'
  gem 'shoulda-matchers', '~> 6.0'
end
