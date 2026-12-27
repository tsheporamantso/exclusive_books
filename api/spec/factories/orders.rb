FactoryBot.define do
  factory :order do
    user { nil }
    status { "MyString" }
    subtotal { "9.99" }
    delivery_fee { "9.99" }
    total { "9.99" }
    currency { "MyString" }
    stripe_payment_intent_id { "MyString" }
    placed_at { "2026-12-27 16:28:56" }
  end
end
