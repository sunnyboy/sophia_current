db = Rails.env.test? ? 1 : 0
port = 6379

options = { :url => "redis://127.0.0.1:#{port}/#{db}"}

Sidekiq.configure_server do |config|
  config.redis = options
end

Sidekiq.configure_client do |config|
  config.redis = options
end
