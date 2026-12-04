require 'rails_helper'

RSpec.describe Author, type: :model do

  it { should have_many(:books) }
  it { should validate_presence_of(:first_name) }
  it { should validate_presence_of(:last_name) }
  it { should validate_presence_of(:date_of_birth) }

  it { should validate_length_of(:first_name).is_at_least(2) }
  it { should validate_length_of(:last_name).is_at_least(2) }

  it { should validate_length_of(:first_name).is_at_most(50) }
  it { should validate_length_of(:last_name).is_at_most(50) }
  it { should validate_length_of(:email).is_at_most(255) }

  it { should validate_comparison_of(:date_of_birth)
    .is_greater_than_or_equal_to(->(_) { 120.years.ago.to_date })
    .with_message("must be a valid past date") }

  it { should validate_comparison_of(:date_of_birth)
    .is_less_than_or_equal_to(->(_) { Date.current})
    .with_message("must be a valid past date")}

  it { should allow_value("tshepo.ramantso@outlook.com")
    .for(:email) }
  
  it { should allow_value(nil)
    .for(:email) }

  it { should_not allow_value("TSHEPO.RAMANTSO.COM")
    .for(:email)
    .with_message("must be a valid email address") }
end
