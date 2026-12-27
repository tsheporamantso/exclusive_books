class Book < ApplicationRecord
  include Rails.application.routes.url_helpers

  has_one_attached :book_image

  belongs_to :author

  belongs_to :user

  has_many :order_items, dependent: :restrict_with_error

  include Validatable

  scope :by_category, ->(category) {
    where("LOWER(category) = ?", category.downcase) if category.present?
  }

  scope :sort_by_category, ->(direction) {
    dir = %w[asc desc].include?(direction&.downcase) ? direction.downcase : "asc"
    order(category: dir)
  }

  def book_image_url
    return nil unless book_image.attached?

    rails_blob_url(book_image, only_path: true)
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
