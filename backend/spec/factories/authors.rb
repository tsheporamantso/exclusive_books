FactoryBot.define do
  factory :author do
    first_name { "Tshepo" }
    last_name { "Ramantso" }
    sequence(:email) { |n| "author#{n}@example.com" }
    contact_number { "0651443709" }
    date_of_birth { "1983-12-19" }
    association :user
  end
end
