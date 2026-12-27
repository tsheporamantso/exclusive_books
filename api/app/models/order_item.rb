class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :book

  validates :book_title, presence: true

  validates :quantity, 
            presence: true,
            numericality: { only_integer: true, greater_than: 0 }

  validates :unit_price, 
            presence: true,
            numericality: { greater_than: 0 }

end
