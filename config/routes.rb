Rails.application.routes.draw do

  devise_for :users, defaults: { format: :json },
    path: '', 
    path_names: {
      sign_in: 'login',
      sign_out: 'logout'
    },
    controllers: {
      sessions: 'sessions' 
    },
    skip: [:registrations] 
  devise_scope :user do
    post 'signup', to: 'registrations#create'
  end


end