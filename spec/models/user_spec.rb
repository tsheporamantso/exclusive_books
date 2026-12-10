require 'rails_helper'

RSpec.describe User, type: :model do
  subject { FactoryBot.build(:user) }

  it { should validate_presence_of(:email) }
  it { should validate_uniqueness_of(:email).case_insensitive }
  it { should allow_value(subject.email).for(:email) }
  it { should_not allow_value("user.com").for(:email) }
  it { should validate_presence_of(:password) }

  describe "authentication" do 
    it "authenticates with valid password" do
      user = FactoryBot.create(:user, password: "password123", password_confirmation: "password123")

      expect(user.encrypted_password).to be_present
      expect(user.valid_password?("password123")).to be true
      expect(user.valid_password?("wrongpassword")).to be false
    end
  end 
end
