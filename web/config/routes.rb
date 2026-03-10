# frozen_string_literal: true

Rails.application.routes.draw do
  ActiveAdmin.routes(self)

  # Health check for Render
  get "/health", to: proc { [200, { "Content-Type" => "application/json" }, [{ status: "ok", service: "MagicAI-O2O", timestamp: Time.current.iso8601 }.to_json]] }

  root to: "home#index"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  scope path: :api, format: :json do
    # POST /api/products and GET /api/products/count
    resources :products, only: [:index, :create] do
      collection do
        get :count
      end
    end
    resources :pos_orders, only: :create do
      collection do
        post :daily_summary
      end
    end

    resources :retool, only: [] do
      collection do
        get :metrics
        get :inventory
        post :adjust_stock
        get :staff_performance
        post :test_edge
      end
    end
    namespace :webhooks do
      post "/app_uninstalled", to: "app_uninstalled#receive"
      post "/app_scopes_update", to: "app_scopes_update#receive"
      post "/customers_data_request", to: "customers_data_request#receive"
      post "/customers_redact", to: "customers_redact#receive"
      post "/shop_redact", to: "shop_redact#receive"
      post "/orders_create", to: "orders_create#receive"
      post "/orders_fulfilled", to: "orders_fulfilled#receive"
    end

    post "/line/send", to: "line#send"
    get "/line/login", to: "line_auth#login"
    get "/line/callback", to: "line_auth#callback"
    post "/line/flex", to: "line#flex"
    post "/line/richmenu/create", to: "line#rich_menu_create"
    post "/line/richmenu/switch_by_tag", to: "line#rich_menu_switch_by_tag"
    post "/line/richmenu/switch_all", to: "line#rich_menu_switch_all"
    post "/line/richmenu/:id/image", to: "line#rich_menu_upload_image"
    post "/line/campaigns/broadcast_by_tag", to: "line_campaigns#broadcast_by_tag"
    post "/line/campaigns/broadcast_by_segment", to: "line_campaigns#broadcast_by_segment"
    get "/line/campaigns", to: "line_campaigns#index"
    post "/line/campaigns", to: "line_campaigns#create"
    get "/line/templates", to: "line_templates#index"
    post "/line/templates", to: "line_templates#create"
    put "/line/templates/:id", to: "line_templates#update"
    delete "/line/templates/:id", to: "line_templates#destroy"
    get "/line/rules", to: "line_rules#index"
    post "/line/rules", to: "line_rules#create"
    put "/line/rules/:id", to: "line_rules#update"
    delete "/line/rules/:id", to: "line_rules#destroy"
    get "/line/settings/status", to: "line_settings#status"
    get "/line/stats", to: "line_stats#index"
    get "/tags/customers", to: "tags#customers"
    get "/tags/customers_counts", to: "tags_counts#index"
    get "/segments", to: "segments#index"
    get "/segments/customers", to: "segments#customers"
    post "/segments/refresh", to: "segments#refresh"
    get "/liff/profile", to: "liff#profile"
    post "/liff/submit", to: "liff#submit"

    get '/credits', to: 'credits#index'
    resources :generation_assets, only: [:index, :create] do
      member do
        get :status
      end
    end

    post '/payments/checkout', to: 'payments#checkout'
    get  '/payments/success',  to: 'payments#success'
    get  '/payments/cancel',   to: 'payments#cancel'
    post '/payments/webhook',  to: 'payments#webhook'
  end

  mount ShopifyApp::Engine, at: "/api"
  get "/api", to: redirect(path: "/") # Needed because our engine root is /api but that breaks frontend routing

  # If you are adding routes outside of the /api path, remember to also add a proxy rule for
  # them in web/frontend/vite.config.js

  # Any other routes will just render the react app
  match "*path" => "home#index", via: [:get, :post]
end
