module Webhooks
  class ProcessApple
    attr_reader :error

    def self.call(params)
      new(params).call
    end

    def initialize(params)
      @params = params.to_h.with_indifferent_access
    end

    def call
      if SubscriptionEvent.exists?(notification_uuid: @params[:notification_uuid])
        Rails.logger.info("[Webhook] Duplicate notification skipped: #{@params[:notification_uuid]}")
        return self
      end

      subscription = Subscription.find_by(transaction_id: @params[:transaction_id])

      unless subscription
        @error = "Subscription not found for transaction_id: #{@params[:transaction_id]}"
        return self
      end

      ActiveRecord::Base.transaction do
        process_event(subscription)
        record_event(subscription)
      end

      self
    rescue ActiveRecord::RecordInvalid => e
      @error = e.message
      self
    end

    def success?
      @error.nil?
    end

    private

    def process_event(subscription)
      case @params[:type]
      when "PURCHASE"
        subscription.update!(
          status:     :active,
          expires_at: @params[:expires_date]
        )
      when "RENEW"
        subscription.update!(
          expires_at: @params[:expires_date]
        )
      when "CANCEL"
        subscription.update!(
          status:       :cancelled,
          cancelled_at: Time.current,
          expires_at:   @params[:expires_date]
        )
      else
        raise ArgumentError, "Unknown event type: #{@params[:type]}"
      end
    end

    def record_event(subscription)
      SubscriptionEvent.create!(
        subscription:      subscription,
        notification_uuid: @params[:notification_uuid],
        event_type:        @params[:type],
        amount:            @params[:amount],
        currency:          @params[:currency],
        purchase_date:     @params[:purchase_date],
        expires_date:      @params[:expires_date]
      )
    end
  end
end
