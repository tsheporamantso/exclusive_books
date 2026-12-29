class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  ALLOWED_STATUSES = %w[pending paid cancelled].freeze

  validates :status, presence: true, inclusion: {
    in: ALLOWED_STATUSES,
    message: "%{value} is not allowed"
  }

  validates :subtotal,
            :delivery_fee,
            :total,
            presence: true,
            numericality: { greater_than_or_equal_to: 0 }

  validates :currency, presence: true, inclusion: { in: %w[ZAR] }
end
