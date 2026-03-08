FactoryBot.define do
  factory :push_subscription do
    association :pushable, factory: :user
    sequence(:endpoint) { |n| "https://fcm.googleapis.com/fcm/send/endpoint_#{n}" }
    p256dh_key { Base64.urlsafe_encode64(SecureRandom.random_bytes(65)) }
    auth_key { Base64.urlsafe_encode64(SecureRandom.random_bytes(16)) }
    active { true }
    user_agent { "Chrome/122" }
  end
end
