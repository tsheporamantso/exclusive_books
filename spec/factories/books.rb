FactoryBot.define do
  factory :book do
    title { "The Great Gaysby" }
    author { "Dumisani Ramantso" }
    price { 668 }
    synopsis { "The great story about the legend Dumisani Ramantso" }
    ratings { 5 }
    category{ "Biography" }
  end
end
