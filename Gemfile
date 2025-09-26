source 'https://rubygems.org'

# 3.2.22.1 breaks WiceGrid and fakes3!
gem 'rails', '3.2.22'
gem 'arel', '3.0.2'

gem 'haml'
gem 'sass'
gem 'devise'
gem "wice_grid", github: 'leikind/wice_grid', branch: 'rails3'
# gem "wice_grid",  '~>3.4.14'
# gem 'wice_grid', git: 'git://github.com/leikind/wice_grid.git', branch: 'rails3'

gem 'test-unit', '~> 3.0'

gem "rails3_acts_as_paranoid", "~>0.2.0"
gem "nested_form", git: 'git://github.com/ryanb/nested_form.git'
gem "unicorn"
gem 'mini_magick'

# NO MINDLESS UPGRADE! UPGRADE WILL NEED CAREFULL TESTS!
gem "acts-as-taggable-on"

# gem "fog", '1.22.0'   # not very compatible with Ruby 2.2 / works
# gem "fog", '1.24.0'   # not very compatible with Ruby 2.2 / works
# gem "fog", '1.25.0'   # compatible with Ruby 2.2 / crashes in Fog::HMAC#setup_sha256
# gem "fog", '1.26.0'   # crashes in Fog::HMAC#setup_sha256
# gem "fog", '1.27.0'   # does not start at all!!! uninitialized constant Fog::AWS::CredentialFetcher (NameError)
# gem "fog", '1.28.0'   # works
gem "fog", '1.32.0'     # works :-)

gem 'unf'
gem 'kaminari'
# DO NOT REMOVE
# gem "recaptcha", require: "recaptcha/rails"
gem 'RedCloth'

# acts_as_markup is not supported by its developers; one of its dependencies wikitext won't build with Ruby 2.0
# gem 'acts_as_markup'

# My fork without wikitext
gem 'acts_as_markup_no_wikitext',
  require: 'acts_as_markup',
  git:     'git://github.com/leikind/acts_as_markup_no_wikitext.git',
  ref:     '72533109856fb7319335efbbfba04836727e701e'

gem "money_parser", '0.0.3'

gem "cancan"

gem 'sidekiq'
gem 'redis-semaphore'
gem 'sinatra', require: false
gem 'slim'
gem 'mysql2', '0.3.18'
gem 'draper'
gem 'underscore-rails'
gem 'zeroclipboard-rails', '~>0.0.13'

gem 'rubyzip'

gem 'dropbox-sdk', require: 'dropbox_sdk'

gem 'elasticsearch'

# <rails-assets.org>
# gem 'rails-assets-keymaster'
# </rails-assets.org>

group :development do
  gem 'thin'
  gem 'annotate', git: 'git://github.com/ctran/annotate_models.git'

  gem 'meta_request'
  gem 'awesome_print'

  gem "faker"

  # CAPISTRANO

  # gem 'capistrano', '~> 3.2.0'
  gem "capistrano-rails"
  gem 'capistrano-rbenv'
  gem 'capistrano-sidekiq'

  # </CAPISTRANO>

  gem "better_errors"
  gem "spring-commands-rspec"
  gem "spring"
  gem 'lol_dba'
end

group :development, :test do
  gem 'quiet_assets'

  gem 'rspec-rails', '~> 2.14.2'
  gem 'shoulda-matchers'
  gem 'factory_girl_rails'
  gem 'database_cleaner'
end

group :production do
  gem 'exception_notification'
end

# Gems used only for assets and not required
# in production environments by default.
group :assets do
  gem 'sass-rails',   '~> 3.2.6'
  gem 'coffee-rails', '~> 3.2.1'

  # See https://github.com/sstephenson/execjs#readme for more supported runtimes
  # gem 'therubyracer'

  gem 'uglifier', '>= 1.0.3'
end

gem 'jquery-rails', '~> 3.1.2'

# NO MINDLESS UPGRADE! UPGRADE WILL NEED CAREFULL TESTS!
gem 'bootstrap-sass', '~> 2.3.2.2'

# To use ActiveModel has_secure_password
# gem 'bcrypt-ruby', '~> 3.0.0'

# To use debugger
# gem 'ruby-debug19', require: 'ruby-debug'
