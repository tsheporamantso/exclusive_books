class Book < ApplicationRecord
  include Rails.application.routes.url_helpers

  has_one_attached :book_image

  belongs_to :author

  validates :title,
            :category,
            length: { minimum: 5, maximum: 50 },
            presence: true

  validates :price,
            numericality: { greater_than: 0 }

  validates :ratings,
            presence: true,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 5  }

  validates :synopsis,
            presence: true,
            length: { minimum: 5, maximum: 2000 }

  validates :published_year, presence: true

  def book_image_url
    return nil unless book_image.attached?

    rails_blob_url(book_image, only_path: false)
  end
end
