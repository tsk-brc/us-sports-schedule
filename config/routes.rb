Rails.application.routes.draw do
  namespace :api do
    resources :states, only: %i[index show]
  end

  get 'up' => 'rails/health#show', as: :rails_health_check
end
