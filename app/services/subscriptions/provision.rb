module Subscriptions
  class Provision
    attr_reader :subscription, :error

    def self.call(params)
      new(params).call
    end

    def initialize(params)
      @user_id        = params[:user_id]
      @transaction_id = params[:transaction_id]
      @product_id     = params[:product_id]
    end

    def call
      existing = Subscription.find_by(transaction_id: @transaction_id)
      if existing
        @subscription = existing
        return self
      end

      @subscription = Subscription.create!(
        user_id:        @user_id,
        transaction_id: @transaction_id,
        product_id:     @product_id,
        status:         :pending
      )

      self
    rescue ActiveRecord::RecordInvalid => e
      @error = e.message
      self
    end

    def success?
      @error.nil?
    end
  end
end
