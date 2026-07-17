Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  namespace :api do
    namespace :v1 do
      # Auth routes
      post 'auth/register', to: 'auth#register'
      post 'auth/login', to: 'auth#login'
      delete 'auth/logout', to: 'auth#logout'
      get 'auth/profile', to: 'auth#profile'
      put 'auth/profile', to: 'auth#update_profile'

      # Property routes
      resources :properties do
        member do
          post :favorite
          delete :unfavorite
          post :inquiry
        end
        collection do
          get :my_listings
          get :search
          get :location_suggestions
          get :city_suggestions
          get :trending
        end
      end

      # Favorites
      resources :favorites, only: [:index, :destroy]

      # Inquiries
      resources :inquiries, only: [:index, :update]

      namespace :admin do
        resources :users, only: [:index, :update, :destroy]
        resources :properties, only: [:index, :update, :destroy]
      end
    end
  end


  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
