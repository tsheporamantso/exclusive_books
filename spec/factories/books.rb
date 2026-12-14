FactoryBot.define do
  factory :book do
    title { "Dumisani Ramantso" }
    association :author
    price { 668 }
    synopsis { "The love I have for my son could not keep me away from him for long. Autobiography of a grieving mother" }
    ratings { 5 }
    category { "Biography" }
    published_year { "2026-01-01" }
    association :user 
  end
end
