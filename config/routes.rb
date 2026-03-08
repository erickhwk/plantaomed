Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # --- Autenticação ---
  get    "/login",                   to: "sessions#new",     as: :login
  get    "/auth/:provider/callback", to: "sessions#create"
  get    "/auth/failure",            to: "sessions#failure"
  delete "/logout",                  to: "sessions#destroy"

  # --- Dev login bypass (apenas development) ---
  if Rails.env.development?
    get "/dev/login", to: "dev/sessions#create", as: :dev_login
  end

  # --- App (autenticado) ---
  root "calendar#index"

  # Calendário (visualização principal)
  get "calendar(/:year/:month)", to: "calendar#show", as: :calendar

  # Plantões (CRUD via Turbo Frames)
  resources :shifts, only: [ :new, :create, :edit, :update, :destroy ]

  # Criação em série
  resource :bulk_shifts, only: [ :new, :create ]

  # Locais
  resources :workplaces, only: [ :index, :new, :create, :edit, :update ]

  # Categorias
  resources :categories, only: [ :index, :new, :create, :edit, :update ]

  # Configurações (notificações, perfil)
  resource :settings, only: [ :show, :update ]

  # Push Subscriptions (owner)
  resources :push_subscriptions, only: [ :create, :destroy ]

  # Compartilhamento
  resources :share_links, only: [ :index, :create, :destroy ]

  # --- PWA ---
  get "manifest",       to: "pwa#manifest", as: :pwa_manifest
  get "service-worker", to: "pwa#service_worker", as: :pwa_service_worker

  # --- Público (via token) ---
  get "shared/:token",              to: "shared_calendar#show", as: :shared_calendar
  get "shared/:token/:year/:month", to: "shared_calendar#show"

  # Inscrição para notificações (visualizador)
  resources :subscribers, only: [ :new, :create, :destroy ],
            path: "shared/:token/subscribe"

  # Push Subscriptions (subscriber)
  post   "shared/:token/push_subscriptions",
         to: "subscriber_push_subscriptions#create",
         as: :subscriber_push_subscriptions
  delete "shared/:token/push_subscriptions/:id",
         to: "subscriber_push_subscriptions#destroy",
         as: :subscriber_push_subscription
end
