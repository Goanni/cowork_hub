Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get    "/login",  to: "sessions#new",     as: :login
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  get  "/signup", to: "users#new",    as: :signup
  post "/signup", to: "users#create"

  get "/profile", to: "profiles#show", as: :profile
  resources :invoices, only: [:index]
  
  resources :notifications, only: [:index, :show]

  resources :zones, only: [:index, :show] do
    resources :workspaces, only: [:index]
  end
  resources :workspaces, only: [:show]
  resources :bookings, only: [:index, :show, :new, :create, :update]

  namespace :api do
    namespace :v1 do
      resources :zones, only: [:index, :show]
      resources :bookings, only: [:index, :show]
      get "notifications/unread_count", to: "notifications#unread_count"
    end
  end

  namespace :admin do
    resources :bookings, only: [:index, :update]
    resources :invoices, only: [:index, :update]
    resources :users, only: [:index, :create, :destroy]
    resources :zones, only: [:index, :new, :create, :edit, :update]
    resources :workspaces, only: [:new, :create, :edit, :update]
  end

  root "zones#index"
end