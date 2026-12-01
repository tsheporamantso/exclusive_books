class Book < ApplicationRecord
  validates :title, :author, length: { minimum: 5, maximum: 200 }, presence: true
  validates :price, numericality: { only_integer: true, greater_than: 0 }, presence: true
end
