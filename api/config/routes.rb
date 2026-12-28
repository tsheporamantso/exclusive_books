Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  scope "/api/v1", defaults: { format: :json } do
    devise_for :users,
      path: "",
      path_names: {
        sign_in: "login",
        sign_out: "logout",
        registration: "signup"
      },
      controllers: {
        sessions: "api/v1/sessions",
        registrations: "api/v1/registrations"
      }
  end

  namespace :api do
    namespace :v1 do
      resources :books, only: [ :index, :show, :create, :update, :destroy ]
      resources :authors, only: [ :index, :show, :create, :update, :destroy ]
      resources :checkouts, only: [ :create ]
    end
  end
end
