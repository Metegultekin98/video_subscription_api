class SubscriptionEvent < ApplicationRecord
  VALID_TYPES = %w[PURCHASE RENEW CANCEL].freeze

  belongs_to :subscription

  validates :notification_uuid, presence: true, uniqueness: true
  validates :event_type, presence: true, inclusion: { in: VALID_TYPES }
  validates :purchase_date, presence: true
  validates :expires_date, presence: true
end
