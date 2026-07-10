Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  devise_for :users, controllers: {
    registrations: 'users/registrations',
    sessions:      'users/sessions'
  }

  # Storefront
  root 'storefront#home'

  # Products
  resources :products, only: [:index, :show]

  # Cart
  resource  :cart, only: [:show]
  resources :cart_items, only: [:create, :update, :destroy]

  # Checkout flow
  resource :checkout, only: [:new, :create] do
    get :payment
    get :success
    get :cancel
  end

  # Orders (accessible via secure token, no login required)
  resources :orders, only: [:show], param: :token

  # Stripe webhooks
  namespace :webhooks do
    post 'stripe', to: 'stripe#create'
  end

  # Customer account (login required)
  namespace :account do
    root 'dashboard#index'
    resources :orders,    only: [:index, :show]
    resource  :profile,   only: [:show, :edit, :update]
    resources :addresses, only: [:index, :create, :update, :destroy]
  end

  # Admin panel (admin role required)
  namespace :admin do
    root 'dashboard#index'
    resources :products do
      member { post :toggle_active }
    end
    resources :categories
    resources :orders, only: [:index, :show, :update]
    resources :users,  only: [:index, :show, :update]
  end
end
