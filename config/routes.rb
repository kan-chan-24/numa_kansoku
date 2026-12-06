Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  root "pages#home"
  get "goodbye", to: "pages#goodbye", as: :goodbye

  # ショートカット（iPhone）から呼ばれるURL。トークンで本人を判定する
  namespace :api do
    match "dives/start", to: "dives#start", via: [:get, :post], as: :dive_start
    match "dives/finish", to: "dives#finish", via: [:get, :post], as: :dive_finish
  end

  # 外部Cronから呼ばれる「3時間たった沈没を計測不能にする」URL
  get "cron/expire", to: "cron#expire"

  get "timeline", to: "timelines#index", as: :timeline
  resources :dives, only: [] do
    resource :excuse, only: [:update, :destroy]
  end
  resources :feed_items, only: [] do
    resources :reactions, only: :create
  end
  get "ranking", to: "rankings#index", as: :ranking
  resources :users, only: [:index, :show] do
    resource :follow, only: [:create, :destroy]
  end

  resource :mypage, only: [:show, :update]
  resources :user_apps, only: [:create, :update, :destroy]
  resource :pause, only: [:create, :destroy]
  resource :token, only: :update
  resources :push_subscriptions, only: :create
  resource :test_ping, only: [] do
    post :start
    post :finish
    post :fake
  end

  get "tutorial/:step", to: "tutorials#show", as: :tutorial, constraints: { step: /[1-6]/ }
  post "tutorial/complete", to: "tutorials#complete", as: :complete_tutorial

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "up" => "rails/health#show", as: :rails_health_check
end
