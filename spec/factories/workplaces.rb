FactoryBot.define do
  factory :workplace do
    association :user
    sequence(:name) { |n| "Hospital #{n}" }
    color { "#6B7280" }
    active { true }
  end
end
