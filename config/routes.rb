Rails.application.routes.draw do
  devise_for :users, defaults: { format: :json },
    path: "",
    path_names: {
      sign_in: "login",
      sign_out: "logout"
    },
    controllers: {
      sessions: "sessions"
    },
    skip: [ :registrations ]
  devise_scope :user do
    post "signup", to: "registrations#create"
  end

  namespace :api do
    namespace :v1 do
      resources :people, only: [ :create, :index ]
      resources :institutions, only: [ :create, :index ]

      resources :materials, only: [ :create, :index, :update, :destroy ]
    end
  end
end
