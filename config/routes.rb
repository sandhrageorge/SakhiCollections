Rails.application.routes.draw do
  resources :orders do
    collection do
      post :import
    end
  end
  devise_for :users
  resources :products
  resources :users

  root to: 'home#index'
end
