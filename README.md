# Sophia - Ruby on Rails Project

A Ruby on Rails 3.2.22 application with comprehensive features including user management, file handling, and real-time communication.

## Features

- **Ruby on Rails 3.2.22** - Stable Rails framework
- **Authentication** - Devise for user management
- **UI Framework** - Bootstrap with HAML templates
- **Database** - MySQL with ActiveRecord
- **Background Jobs** - Sidekiq for asynchronous processing
- **File Storage** - Fog integration with cloud storage
- **Search** - Elasticsearch integration
- **Testing** - RSpec test suite
- **Deployment** - Capistrano deployment configuration

## Development Setup

### Prerequisites

- Ruby (version specified in `.rbenv-version`)
- MySQL database
- Redis (for Sidekiq)
- Elasticsearch

### Installation

1. **Clone and setup the project:**
   ```bash
   git clone <repository-url>
   cd sophia_current
   ```

2. **Install dependencies:**
   ```bash
   bundle install
   ```

3. **Database setup:**
   ```bash
   rake db:create
   rake db:migrate
   rake db:seed
   ```

4. **Configuration:**
   - Copy `config/aws.yml.template` to `config/aws.yml` and configure your AWS settings
   - Set up other configuration files as needed

5. **Start the application:**
   ```bash
   rails server
   ```

### Development Tools

- **Testing:** `rspec` or `rake spec`
- **Console:** `rails console`
- **Background jobs:** Start Sidekiq with `bundle exec sidekiq`
- **Code quality:** RuboCop configuration available in `.rubocop.yml`

### Deployment

The project uses Capistrano for deployment. Configuration files are in the `config/` directory.

```bash
cap production deploy
```

## Project Structure

- **app/** - Main application code (models, views, controllers)
- **config/** - Configuration files
- **db/** - Database migrations and schema
- **spec/** - RSpec test files
- **vendor/** - Third-party code and assets
- **sophia_websocket_server/** - WebSocket server implementation

## Contributing

1. Create a feature branch
2. Make your changes
3. Add tests for your changes
4. Run the test suite
5. Submit a pull request

## Notes

This is a legacy Rails 3.2.22 application. Please be mindful of version compatibility when adding new gems or making significant changes.