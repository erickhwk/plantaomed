FactoryBot.define do
  factory :share_link do
    association :user
    token { SecureRandom.urlsafe_base64(16) }
    active { true }
  end
end
