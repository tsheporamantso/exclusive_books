FactoryBot.define do
  factory :book do
    title { "Dumisani Ramantso" }
    author { "Matshidiso Ramantso" }
    price { 668 }
    synopsis { "The love I have for my son could not keep me away from him for long. Autobiography of a grieving mother" }
    ratings { 5 }
    category { "Biography" }
  end
end
