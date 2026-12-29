require 'rails_helper'

RSpec.describe OrderItem, type: :model do
  it { should belong_to(:order) }
  it { should belong_to(:book) }

  it { should validate_presence_of(:book_title) }
  it { should validate_presence_of(:quantity) }
  it { should validate_presence_of(:unit_price) }

  it { should validate_numericality_of(:unit_price) }
  it { should validate_comparison_of(:unit_price).is_greater_than(0) }

  it { should validate_numericality_of(:quantity).only_integer }
  it { should validate_comparison_of(:quantity).is_greater_than(0) }
end
