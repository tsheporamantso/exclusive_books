require 'rails_helper'

RSpec.describe Book, type: :model do
  describe "validation" do
    it "does not create book with empty attributes" do
      book = Book.new

      expect(book).not_to be_valid
    end
  end

  it { should belong_to(:author) }

  it { should validate_presence_of(:title) }
  it { should validate_presence_of(:category) }
  it { should validate_presence_of(:synopsis) }
  it { should validate_presence_of(:published_year) }
  it { should validate_numericality_of(:price) }
  it { should validate_numericality_of(:ratings) }


  it { should validate_comparison_of(:price).is_greater_than(0) }
  it { should validate_comparison_of(:ratings).is_less_than_or_equal_to(5) }
  it { should validate_comparison_of(:ratings).is_greater_than_or_equal_to(0) }

  it { should validate_length_of(:title).is_at_least(5) }
  it { should validate_length_of(:category).is_at_least(5) }
  it { should validate_length_of(:synopsis).is_at_least(5) }

  it { should validate_length_of(:title).is_at_most(50) }
  it { should validate_length_of(:category).is_at_most(50) }
  it { should validate_length_of(:synopsis).is_at_most(2000) }

  context "book_image attachment" do
    let(:book) { FactoryBot.build(:book) }

    it "is valid with a JPEG. PNG, WebP image under 5MB" do
      book.book_image.attach(
        io: StringIO.new("fate image bytes"),
        filename: "cover.jpg",
        content_type: "image/jpeg"
      )

      expect(book).to be_valid
    end

    it "is invalid with an unsuported file type" do
      book.book_image.attach(
        io: StringIO.new("fake pdf bytes"),
        filename: "document.pdf",
        content_type: "application/pdf"
      )

      expect(book).not_to be_valid
      expect(book.errors[:book_image]).to include("must be a JPEG, PNG, or WebP image")
    end

    it "is invalid when larger than 5MB" do
      book.book_image.attach(
      io: StringIO.new("a" * 6.megabytes),
      filename: "huge_cover.png",
      content_type: "image/png"
    )

    expect(book).not_to be_valid
    expect(book.errors[:book_image]).to include("is too big (maximum size is 5MB)")
    end
  end
end
