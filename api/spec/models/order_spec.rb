require 'rails_helper'

RSpec.describe Order, type: :model do
  it { should belong_to(:user) }

  it { should validate_presence_of(:status) }
  it { should validate_presence_of(:subtotal) }
  it { should validate_presence_of(:delivery_fee) }
  it { should validate_presence_of(:total) }
  it { should validate_presence_of(:currency) }

  it { should allow_value("pending").for(:status) }
  it { should allow_value("paid").for(:status) }
  it { should allow_value("cancelled").for(:status) }

  it do
    is_expected.not_to allow_value("mystery")
      .for(:status)
      .with_message("mystery is not allowed")
  end

  it { should validate_numericality_of(:subtotal)
    .is_greater_than_or_equal_to(0)
  }
  it { should validate_numericality_of(:total)
    .is_greater_than_or_equal_to(0)
  }
  it { should validate_numericality_of(:delivery_fee)
    .is_greater_than_or_equal_to(0)
  }

  it do
    should validate_inclusion_of(:currency).
      in_array([ 'ZAR' ])
  end
end
