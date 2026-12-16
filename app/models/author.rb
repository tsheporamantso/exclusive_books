class Author < ApplicationRecord
  has_many :books, dependent: :destroy
  belongs_to :user

  validates :first_name, :last_name,
            presence: true,
            length: { minimum: 2, maximum: 50  }
  validates :date_of_birth,
            presence: true,
            comparison: {
              greater_than_or_equal_to: -> { 120.years.ago.to_date },
              less_than_or_equal_to: -> { Date.current },
              message: "must be a valid past date"
            }

  # Remove accidental spaces and standardizes casing
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email,
            uniqueness: { case_sensitive: false },
            length: { maximum: 255 },
            format: {
              with: URI::MailTo::EMAIL_REGEXP,
              allow_blank: true,
              message: "must be a valid email address"
            }
end
