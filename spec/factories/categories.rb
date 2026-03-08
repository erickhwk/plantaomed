FactoryBot.define do
  factory :category do
    association :user
    sequence(:name) { |n| "Categoria #{n}" }
    color { "#6B7280" }
    default { false }
  end
end
