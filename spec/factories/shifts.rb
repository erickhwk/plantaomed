FactoryBot.define do
  factory :shift do
    association :user
    association :workplace
    association :category
    date { Date.today }
    period { :day }
    notes { nil }
  end
end
