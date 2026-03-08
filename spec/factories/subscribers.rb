FactoryBot.define do
  factory :subscriber do
    association :share_link
    name { "João Silva" }
    sequence(:email) { |n| "subscriber#{n}@example.com" }
    notify_push { true }
    notify_email { false }
  end
end
