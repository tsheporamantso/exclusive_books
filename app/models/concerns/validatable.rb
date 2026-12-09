module Validatable
  extend ActiveSupport::Concern

  included do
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
  end
end
