source 'https://rubygems.org'

gemspec

platforms :jruby do
  gem 'activerecord-jdbcsqlite3-adapter'
end

version = ENV['RAILS_VERSION'] || 'default'

platforms :ruby do
  if version.start_with?('4.2', '5.0')
    gem 'sqlite3', '~> 1.3.13'
  elsif version.start_with?('8.')
    # Rails 8.0+ prefers sqlite3 >= 2.1
    gem 'sqlite3', '>= 2.1'
  else
    gem 'sqlite3', '~> 1.4'
  end
end

# Ruby 3.4+ removed csv/logger from the default gems. concurrent-ruby 1.3.5+
# also stopped depending on logger, which breaks ActiveSupport on Ruby 2.6/2.7.
gem 'csv'
gem 'logger'

case version
when 'master'
  gem 'railties', { git: 'https://github.com/rails/rails.git' }
  gem 'arel', { git: 'https://github.com/rails/arel.git' }
when 'default'
  gem 'railties', '>= 6.0'
else
  gem 'railties', "~> #{version}"
end
