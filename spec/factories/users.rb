FactoryBot.define do
  factory :user do
    sequence(:uid) { |n| "uid_#{n}" }
    provider { "google_oauth2" }
    name { "Dr. Murilo" }
    sequence(:email) { |n| "user#{n}@example.com" }
    avatar_url { nil }
    notify_self { true }
    notify_time { "19:00" }
    notify_push { true }
    notify_email { false }

    after(:create) do |user|
      user.seed_default_categories!
    end
  end
end
