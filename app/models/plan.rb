class Plan < ApplicationRecord
  validates :product_id, presence: true, uniqueness: true
  validates :name, presence: true
  validates :interval_days, presence: true, numericality: { greater_than: 0 }
end
