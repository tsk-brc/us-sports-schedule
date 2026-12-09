Rails.application.routes.draw do
  root 'states#index'
  resources :states, only: %i[index show]

  get 'up' => 'rails/health#show', as: :rails_health_check
end
