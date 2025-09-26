#!/bin/bash

# Deployment setup script for Sophia project

echo "🚀 Setting up Sophia production deployment..."

# 1. Copy AWS config from template
if [ ! -f config/aws.yml ]; then
    echo "📄 Creating aws.yml from template..."
    cp config/aws.yml.template config/aws.yml
fi

# 2. Set environment variables (if not already set)
if [ -z "$AWS_ACCESS_KEY_ID" ]; then
    echo "⚠️  AWS_ACCESS_KEY_ID not set!"
    echo "Please run:"
    echo "export AWS_ACCESS_KEY_ID='your_key_here'"
fi

if [ -z "$AWS_SECRET_ACCESS_KEY" ]; then
    echo "⚠️  AWS_SECRET_ACCESS_KEY not set!"
    echo "Please run:"
    echo "export AWS_SECRET_ACCESS_KEY='your_secret_here'"
fi

# 3. Install dependencies
echo "📦 Installing Ruby gems..."
bundle install --deployment --without development test

# 4. Setup database
echo "🗄️  Setting up database..."
bundle exec rake db:create db:migrate RAILS_ENV=production

# 5. Precompile assets
echo "🎨 Precompiling assets..."
bundle exec rake assets:precompile RAILS_ENV=production

echo "✅ Deployment setup complete!"
echo "Don't forget to set your AWS credentials as environment variables!"
