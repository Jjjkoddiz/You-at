Rails.application.routes.draw do
  namespace :api, format: "json" do
    namespace :v1 do
      get "welcome/index"
      get "welcome/about"
    end
  end

  resources :subscriptions, only: :create

  # Стажировки и обсуждения для вошедших пользователей
  resources :internships, only: [:index, :show] do
    resources :comments, only: [:create, :destroy]
  end

  resources :favorites, only: [:create, :destroy]

  # Профиль
  get "profile", to: "profile#show", as: :profile
  get "profile/edit", to: "profile#edit", as: :edit_profile
  put "profile", to: "profile#update"

  # Приглашения
  get "invites", to: "invites#index", as: :invites
  get "invites/:token", to: "invites#use", as: :use_invite
  post "invites/create_user", to: "invites#create_user", as: :create_user
  patch "invites/:id", to: "invites#update", as: :invite

  # Административная часть
  namespace :admin do
    resources :subscriptions, only: :index

    get "home/index"
    resources :favorites
    resources :internships
    resources :companies
    get "profile", to: "profiles#show"
  end

  get "about", to: "pages#about"

  devise_for :users

  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"
end