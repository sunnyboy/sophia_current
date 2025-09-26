require 'sidekiq/web'

Sophia::Application.routes.draw do

  constraint = lambda do |request|
    request.env["warden"].authenticate? && (Rails.env.development? || request.env['warden'].user.super_admin?)
  end

  constraints constraint do
    # mount Sidekiq::Web => '/sq'
    mount Sidekiq::Web, at: '/sq'
  end

  resources :dims

  resources :invitations

  match 'zip/:id/:ids_hash' => 'zip_downloads#show', :as => :zip, :via => :get

  resources :dropbox_auto_import_configurations

  match 'ah_sessions/:id/:code/:user_id' => 'ah_sessions#create', :as => :start_ah_session, :via => :get

  match 'ah_sessions_with_sq/:id/:code/:user_id' => 'saved_query_email_redirections#show', :as => :start_ah_session_with_sq, :via => :get

  match 'open_sq/:id' => 'saved_query_email_redirections#show', :as => :open_sq, :via => :get

  match 'open_doc/:id' => 'document_email_redirections#show', :as => :open_doc, :via => :get


  match 'docs/:doc_id/download/:version' => 'doc/downloads#show', :as => :version_doc_download, :via => :get

  match 'search'       => 'searches#show',       as: :search,       via: :get
  match 'debug_search/:id' => 'debug_searches#show', as: :debug_search, via: :get

  resources :relogins

  resources :ah_context_switches

  resources :hide_column_configurations

  resources :force_imports

  resources :saved_query_email_redirections

  resources :galleries

  match 'pub/:id/:code' => 'pubs#show', :as => :pub, :via => :get
  # resources :pubs

  resources :dropbox_manual_imports

  resource :qa_visible_change
  resource :filters_visible_change

  match 'confirmation_notification' => 'confirmation_notifications#show', :as => :confirmation_notification, :via => :get

  resource :remember_selected_docs

  resources :doc_icons

  resources :zip_requests

  resources :autocomplete_contacts
  resources :autocomplete_projects
  resources :autocomplete_categories

  resources :autocomplete_filled_options
  resources :autocomplete_paid_options

  resources :tags # one controller serves two resources

  resource :doc_bulk_deletions
  resource :doc_bulk_ignores
  resource :doc_bulk_edits
  resource :doc_bulk_shares

  resource :doc_moves

  resources :docs do

    resources :picking_docs

    resources :strict_queries do
      resources :picking_docs
    end

    resources :tags # do not include into a module: one controller serves two resources

    resources :version_uploads

    resources :link_comments,      module: "doc"
    resources :link_redirects,     module: "doc"
    resources :readonly_projects,  module: "doc"
    resources :payments,           module: "doc"
    resources :document_amounts,   module: "doc"
    resources :document_links,     module: "doc"

    resources :thumbnail_statuses,       module: "doc"
    resources :shares,                   module: "doc"
    resources :deletion_requests,        module: "doc"
    resource  :renaming,                 module: "doc"
    resource  :download,                 module: "doc"
    resource  :project_change,           module: "doc"
    resource  :type_change,              module: "doc"
    resource  :sender_change,            module: "doc"
    resource  :recipient_change,         module: "doc"
    resource  :reference_change,         module: "doc"
    resource  :dropbox_link_change,      module: "doc"
    resource  :booking_reference_change, module: "doc"
    resource  :currency_change,          module: "doc"
    resource  :time_change,              module: "doc"
    resource  :tag_change,               module: "doc"

    resource  :filled_flag,              module: "doc"
    resource  :paid_flag,                module: "doc"
    resource  :doc_type,                 module: "doc"


    resource  :document_date_change,     module: "doc"
    resource  :delivery_date_change,     module: "doc"
    resource  :property_downgrade,       module: "doc"
    resource  :privacy_change,           module: "doc"
    resource  :booked_change,            module: "doc"
    resource  :bookable_change,          module: "doc"

    collection do
      get 'uploaded'
    end

    resources :autocomplete_projects
    resources :autocomplete_categories
    resources :autocomplete_senders
    resources :autocomplete_recipients

  end

  resources :saved_queries do
    resource  :quick_access_changes,       module: "saved_query"
    resource  :bulk_exclusions,            module: "saved_query"
    resources :saved_query_shares,         module: "saved_query"

    resource  :tag_change,                 module: "saved_query"
    resource  :rename,                     module: "saved_query"
    resources :autocomplete_category_tags, module: "saved_query"
  end

  resources :folders

  resources :strict_queries do
    resources :docs
  end

  resources :free_queries do
    resources :docs
  end

  resources :grid_states do |gs|
    resource :stats
  end

  resources :libraries do |setup|
    resources :invitations
    resources :uploads
    resources :dropbox_uploads
  end

  resource :logout
  resources :logs

  resource :auto_sharing_configuration

  resource :profile do
    collection do
      get 'search_available_users'
      get 'search_available_groups'
    end
    member do
      get 'validate_email'
      post 'revert_email'
    end
  end

  resource :context
  resources :library_redirects

  resources :employments do |employment|
    resource :role
  end

  resources :invitation_acceptances
  resources :accounts
  resources :positions

  resources :groups
  resources :projects
  resources :categories
  resources :contacts do
    resource :photo_uploads
  end
  resources :other_library_users

  devise_for :users, :controllers => { :registrations => "registrations" }
  get "home/index"

  resources :files

  # The priority is based upon order of creation:
  # first created -> highest priority.

  # Sample of regular route:
  #   match 'products/:id' => 'catalog#view'
  # Keep in mind you can assign values other than :controller and :action

  # Sample of named route:
  #   match 'products/:id/purchase' => 'catalog#purchase', :as => :purchase
  # This route can be invoked with purchase_url(:id => product.id)

  match 'language/:lang' => 'language#update', :as => :language, :via => :put

  # Sample resource route (maps HTTP verbs to controller actions automatically):
  #   resources :products

  # Sample resource route with options:
  #   resources :products do
  #     member do
  #       get 'short'
  #       post 'toggle'
  #     end
  #
  #     collection do
  #       get 'sold'
  #     end
  #   end

  # Sample resource route with sub-resources:
  #   resources :products do
  #     resources :comments, :sales
  #     resource :seller
  #   end

  # Sample resource route with more complex sub-resources
  #   resources :products do
  #     resources :comments
  #     resources :sales do
  #       get 'recent', :on => :collection
  #     end
  #   end

  # Sample resource route within a namespace:
  #   namespace :admin do
  #     # Directs /admin/products/* to Admin::ProductsController
  #     # (app/controllers/admin/products_controller.rb)
  #     resources :products
  #   end

  # You can have the root of your site routed with "root"
  # just remember to delete public/index.html.
  root :to => 'home#index'

  # See how all your routes lay out with "rake routes"

  # This is a legacy wild controller route that's not recommended for RESTful applications.
  # Note: This route will make all actions in every controller accessible via GET requests.
  # match ':controller(/:action(/:id))(.:format)'
end
