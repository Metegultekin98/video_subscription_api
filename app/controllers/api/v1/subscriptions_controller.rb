module Api
  module V1
    class SubscriptionsController < ApplicationController
      def provision
        result = Subscriptions::Provision.call(provision_params)

        if result.success?
          render json: {
            subscription_id: result.subscription.id,
            status: result.subscription.status
          }, status: :created
        else
          render json: { error: result.error }, status: :unprocessable_entity
        end
      end

      private

      def provision_params
        params.require(:subscription).permit(
          :user_id,
          :transaction_id,
          :product_id
        )
      end
    end
  end
end
