class Book < ApplicationRecord
  validates :title, :author, :synopsis length: { minimum: 5, maximum: 500 }, presence: true
  validates :price, numericality: { only_integer: true, greater_than: 0 }, presence: true
  validates :ratings, length: { in: 1..5  }, presence: true
end
