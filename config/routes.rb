# ============================================
# Define todas las rutas de la aplicación
# ============================================
Rails.application.routes.draw do
  devise_for :admins, skip: [ :registrations ]
  devise_for :users
  root "home#index"
  # Solo disponible en development y test
  if Rails.env.development? || Rails.env.test?
    delete "load_test/cleanup", to: "load_test#cleanup"
  end

  # Política de privacidad / Habeas Data
  get "politica-de-privacidad", to: "home#politica_privacidad", as: "politica_privacidad"

  # Ruta del perfil
  get "perfil", to: "home#miPerfil", as: "profile"

  # Ruta de la pagina de eventos
  get "pagina_eventos", to: "home#pagina_eventos", as: "pagina_eventos"
  # /eventos/:id no tiene controlador propio: redirige a la página real del evento
  get "eventos/:id", to: redirect { |params, _req| "/pagina_eventos?id=#{params[:id]}" },
                     constraints: { id: /\d+/ }, as: "evento"

  # Rutas para Compras (RF-06, RF-12)
  resources :compras, only: [ :index, :show, :create, :new ] do
    member do
      get  :pago
      post :confirmar_pago
      patch :cancelar
    end
  end
  get "mis_compras", to: "compras#index", as: "mis_compras"

  # Validación de boletos por QR — accesible para el personal del recinto
  get "validar/:token", to: "validacion#show", as: "validar_boleto"
  post "validar/:token", to: "validacion#confirmar", as: "confirmar_validacion"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :admin do
    get "dashboard", to: "dashboard#index"
    resources :eventos do
      resources :zonas
    end
     resources :usuarios, only: [:index, :new, :create, :show]
    resources :reportes, only: [ :index ] do
      collection { get :export }
    end
  end

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end