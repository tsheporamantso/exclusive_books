require 'rails_helper'

RSpec.describe Book, type: :model do
  
  describe "validation" do
    it "does not create book with empty attributes" do
      book = Book.new

      expect(book).not_to be_valid
    end
  end
 
  it { should validate_presence_of(:author) }
  it { should validate_presence_of(:title) }
  it { should validate_presence_of(:category) }
  it { should validate_presence_of(:synopsis) }
  it { should validate_numericality_of(:price) }
  it { should validate_numericality_of(:ratings) }

  it { should validate_comparison_of(:price).is_greater_than(0) }
  it { should validate_comparison_of(:ratings).is_less_than_or_equal_to(5) }
  it { should validate_comparison_of(:ratings).is_greater_than_or_equal_to(0) }

  it { should validate_length_of(:author).is_at_least(5) }
  it { should validate_length_of(:title).is_at_least(5) }
  it { should validate_length_of(:category).is_at_least(5) }
  it { should validate_length_of(:synopsis).is_at_least(5) }
  
  it { should validate_length_of(:author).is_at_most(50) }
  it { should validate_length_of(:title).is_at_most(50) }
  it { should validate_length_of(:category).is_at_most(50) }
  it { should validate_length_of(:synopsis).is_at_most(2000) }

end
