module Api
  module V1
    class WebhooksController < ApplicationController
      def apple
        result = Webhooks::ProcessApple.call(webhook_params)

        if result.success?
          render json: {}, status: :ok
        else
          Rails.logger.error("[Webhook] Failed: #{result.error}")
          render json: { error: result.error }, status: :unprocessable_entity
        end
      end

      private

      def webhook_params
        params.permit(
          :notification_uuid,
          :type,
          :transaction_id,
          :product_id,
          :amount,
          :currency,
          :purchase_date,
          :expires_date
        )
      end
    end
  end
end
