class Book < ApplicationRecord
  include Rails.application.routes.url_helpers

  has_one_attached :book_image

  belongs_to :author

  validate :acceptable_book_image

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

  private

  def acceptable_book_image
    return unless book_image.attached?

    # 1. Validate File Size (e.g., max 5 MB)
    unless book_image.blob.byte_size <= 5.megabytes
      errors.add(:book_image, "is too big (maximum size is 5MB)")
    end

    # 2. Validate Content Type (JPEG, PNG, WebP)
    acceptable_types = [ "image/jpeg", "image/png", "image/webp" ]
    unless acceptable_types.include?(book_image.blob.content_type)
      errors.add(:book_image, "must be a JPEG, PNG, or WebP image")
    end
  end
end
