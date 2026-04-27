class Subscription < ApplicationRecord
  enum :status, { pending: 0, active: 1, cancelled: 2 }

  belongs_to :plan, foreign_key: :product_id,
             primary_key: :product_id,
             optional: true
  has_many :subscription_events, dependent: :destroy

  validates :user_id, presence: true
  validates :transaction_id, presence: true, uniqueness: true
  validates :product_id, presence: true
  validates :status, presence: true

  scope :active_for_user, ->(user_id) {
    where(user_id: user_id)
      .where(status: [ :active, :cancelled ])
      .where("expires_at > ?", Time.current)
  }

  def has_active_access?
    active? || (cancelled? && expires_at&.future?)
  end
end
