FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password" }
    sequence(:nickname) { |n| "観測員#{n}" }
    icon { "🐸" }
  end
end
