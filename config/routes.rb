Rails.application.routes.draw do
  resources :users
  devise_for :users, path: 'auth'

  
  resources :book_instances do
    member do
      get :borrow  # Formular anzeigen
      patch :do_borrow  # Ausleihe speichern
      patch :return  # Rückgabe
    end
  end
  
  
  resources :authors
  resources :books

  get "up" => "rails/health#show", as: :rails_health_check
  
  # Root-Route nicht vergessen!
  root "books#index"
end
