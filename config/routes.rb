Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :subscriptions, only: [] do
        collection do
          post :provision
        end
      end

      namespace :webhooks do
        post :apple
      end
    end
  end
end
