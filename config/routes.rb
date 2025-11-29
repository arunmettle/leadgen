Rails.application.routes.draw do
  get "home/index"
  get "dashboard", to: "dashboard#show"
  devise_for :users

  resource :profile, only: %i[show edit update], controller: :profiles
  resource :profile, only: [] do
    resources :testimonials, only: %i[index new create edit update destroy] do
      collection do
        get :review
      end
      member do
        post :publish
      end
    end
    resources :testimonial_requests, only: %i[index new create]
  end
  resources :agents, only: :show
  resources :funnels, only: %i[index show new create edit update destroy] do
    collection do
      get :new_ai
      post :create_ai
    end

    resources :funnel_steps, only: %i[index new create edit update destroy] do
      member do
        post :move_up
        post :move_down
      end
      resources :form_fields, only: %i[new create edit update destroy] do
        member do
          post :move_up
          post :move_down
        end
      end
    end
  end
  resources :leads, only: %i[index show]

  namespace :admin do
    resources :agents, only: %i[index show edit update]
  end

  namespace :public, path: "" do
    get "/f/:slug/:step_position", to: "funnels#show_step", as: :public_funnel_step, constraints: { step_position: /\d+/ }
    post "/f/:slug/:step_position", to: "funnels#submit_step", constraints: { step_position: /\d+/ }
    get "/f/:slug", to: "funnels#show", as: :public_funnel
    post "/f/:slug", to: "funnels#submit", as: :submit_public_funnel
    get "/f/:slug/thank-you", to: "funnels#thank_you", as: :public_funnel_thank_you
    get "/a/:slug", to: "profiles#show", as: :public_profile
    get "/t/:token", to: "testimonials#new", as: :new_public_testimonial
    post "/t/:token", to: "testimonials#create", as: :public_testimonials
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  root "home#index"
end
