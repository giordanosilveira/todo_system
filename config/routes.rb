Rails.application.routes.draw do

  # Sessões (login/logout)
  resources :sessions, only: [ :new, :create ]
  delete "/logout", to: "sessions#destroy", as: "logout"

  # Usuários (cadastro)
  get "/users/me", to: "users#me"
  get "/users/adm-list", to: "users#adm_list", as: "adm_list_users"
  patch "/users/me", to: "users#update_me"
  delete "/users/delete_me", to: "users#delete_me"
  resources :users, only: [ :new, :create, :index, :edit, :update, :destroy ]


  # Tarefas (CRUD completo)
  resources :tasks

  # Tags (CRUD completo)
  resources :tags

  # Página inicial
  root "tasks#index"

  # Rota de status (pode manter se quiser para monitoramento)
  get "up" => "rails/health#show", as: :rails_health_check
end
