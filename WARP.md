# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

Sophia is a Ruby on Rails 3.2.22 document management system with multi-user libraries, file handling, and real-time communication. It's a legacy application requiring careful version management.

**Key Technologies:**
- Ruby 2.2.4 (specified in `.rbenv-version`)
- Rails 3.2.22 (legacy version - be mindful of compatibility)
- MySQL with ActiveRecord ORM
- Elasticsearch for document search and indexing
- Sidekiq for background job processing
- Redis for caching and job queuing
- WebSocket server for real-time communication
- Fog for cloud storage integration
- HAML templates with Bootstrap 2.3.2
- RSpec for testing

## Core Architecture

### Document Management System
The system is built around a sophisticated document management architecture:

- **DocumentBase** (base class) → **Document** and **DocumentFile** (STI pattern)
- **Library** represents organizations/companies with multi-tenancy
- **User** model with employment-based library access via **Employment**
- Document sharing system via **Share** model
- Elasticsearch integration for full-text search with per-library indexing
- Background processing for file indexing, thumbnails, and imports

### Multi-Library Architecture
- Libraries act as isolated workspaces with their own documents, users, and attributes
- Employment model manages user-library relationships with roles (admin, regular)
- Global vs. library-scoped attributes (projects, contacts, categories)
- Document sharing within and across libraries

### Key Models Hierarchy
```
User ←→ Employment ←→ Library
  ↓                      ↓
Documents              Attributes (Projects, Contacts, Categories)
  ↓
Shares, Tags, Document Versions
```

## Common Development Commands

### Basic Rails Operations
```bash
# Start the application
rails server

# Rails console
rails console

# Database operations
rake db:create
rake db:migrate
rake db:seed

# Run tests
rspec
rake spec

# Run specific test file
rspec spec/models/user_spec.rb
```

### Background Jobs & Services
```bash
# Start Sidekiq for background jobs
bundle exec sidekiq

# Start WebSocket server
cd sophia_websocket_server
bundle exec ./control_sophia_websocket_server.rb start

# Stop WebSocket server
cd sophia_websocket_server
bundle exec ./control_sophia_websocket_server.rb stop
```

### Code Quality & Linting
```bash
# Run RuboCop (configured in .rubocop.yml)
rubocop

# Auto-correct RuboCop violations
rubocop -a
```

### Custom Rake Tasks

#### Elasticsearch Management
```bash
# Check indexing statistics across all libraries
rake app:indexing_stats

# Create Elasticsearch indices for all libraries
rake app:create_elasticsearch_index_for_all_libraries

# Run indexing for specific library (set lib=<library_id> number=<count>)
rake app:run_indexing lib=1 number=100

# Run indexing for all unindexed documents
rake app:run_indexing_for_all_unindexed

# Seed Elasticsearch with all documents
rake app:elastic_seed
```

#### Redis & Sidekiq Management
```bash
# Flush Redis databases
rake app:flush_redis

# Get job statistics per worker
rake app:get_stats_per_worker

# Delete jobs for specific worker (set WORKER=<worker_class>)
rake app:delete_jobs_of_worker WORKER=DocumentIndexerWorker

# Clean up Sidekiq data
rake app:delete_all_sidekiq_data

# Delete Redis caches
rake app:delete_url_cache
rake app:delete_selected_docs_data
rake app:delete_share_queue_data
```

#### Document & Data Management
```bash
# Recalculate document counts for attributes
rake app:recalculate_document_counts

# Update deletion request flags for all documents
rake app:update_set_move_and_explicit_deletion_request_present

# Generate secret access codes for documents
rake app:regenerate_secret_access_codes
```

### Deployment
```bash
# Deploy to production using Capistrano
cap production deploy

# The deployment automatically:
# - Restarts Rails app via Unicorn
# - Restarts WebSocket server
# - Runs bundle install
# - Links shared directories and files
```

## Development Setup Requirements

### Prerequisites
- Ruby 2.2.4 (use rbenv: `rbenv install 2.2.4`)
- MySQL database server
- Redis server (for Sidekiq and caching)
- Elasticsearch (for document search)

### Configuration Files
- Copy `config/aws.yml.template` to `config/aws.yml` for cloud storage
- Ensure `config/database.yml` is properly configured
- Check `config/elasticsearch.yml` for search configuration
- Review `config/sidekiq.yml` for background job settings

## Important Development Notes

### Legacy Rails Considerations
- This is Rails 3.2.22 - avoid modern Rails patterns and gems
- Use `attr_accessible` instead of strong parameters
- ActiveRecord queries use older syntax (e.g., `where()` conditions)
- Asset pipeline is enabled but uses older Sprockets version

### Key Patterns in Codebase
- **STI (Single Table Inheritance):** Documents use STI with DocumentBase → Document/DocumentFile
- **Paranoid Deletion:** Uses `rails3_acts_as_paranoid` for soft deletes
- **Mixins:** Controllers heavily use mixins for shared functionality
- **Background Jobs:** Sidekiq workers handle file processing, indexing, and imports
- **Multi-tenancy:** Library-scoped data with employment-based access control

### Testing Strategy
- RSpec 2.14.2 for testing framework
- Factory Girl for test data generation
- Database Cleaner for test isolation
- Shoulda matchers for model testing

### Background Processing Architecture
The application uses Sidekiq extensively for:
- Document indexing in Elasticsearch
- File processing and thumbnail generation
- Email notifications and invitations
- Dropbox imports and synchronization
- Library setup and cleanup tasks

### WebSocket Integration
Separate WebSocket server (`sophia_websocket_server/`) provides real-time features:
- Independent Gemfile and bundle
- Daemon-controlled with start/stop scripts
- Deployed separately but managed through Capistrano

## File Organization Patterns

- **Models:** Complex associations and scopes, heavy use of STI
- **Controllers:** Modular design with many mixins for shared functionality
- **Custom Libraries:** `lib/` contains domain-specific extensions and utilities
- **Background Jobs:** Workers in `app/workers/` (implied from usage patterns)
- **Search Integration:** Elasticsearch integration likely in `lib/elastic/` namespace