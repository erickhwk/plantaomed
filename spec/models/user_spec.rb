# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:shifts).dependent(:destroy) }
    it { is_expected.to have_many(:workplaces).dependent(:destroy) }
    it { is_expected.to have_many(:categories).dependent(:destroy) }
    it { is_expected.to have_many(:share_links).dependent(:destroy) }
    it { is_expected.to have_many(:push_subscriptions).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:provider) }
    it { is_expected.to validate_presence_of(:uid) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_uniqueness_of(:uid).scoped_to(:provider) }
  end

  describe ".from_omniauth" do
    let(:auth_hash) do
      OmniAuth::AuthHash.new(
        provider: "google_oauth2",
        uid: "123456",
        info: {
          name: "Dr. Murilo",
          email: "murilo@example.com",
          image: "https://example.com/avatar.jpg"
        }
      )
    end

    context "when user does not exist" do
      it "creates a new user" do
        expect { User.from_omniauth(auth_hash) }.to change(User, :count).by(1)
      end

      it "seeds default categories for the new user" do
        user = User.from_omniauth(auth_hash)
        expect(user.categories.count).to eq(4)
        expect(user.categories.pluck(:name)).to contain_exactly(
          "Plantão", "Troca", "Plantão PG", "Coringa"
        )
      end
    end

    context "when user already exists" do
      before { User.from_omniauth(auth_hash) }

      it "returns the existing user" do
        expect { User.from_omniauth(auth_hash) }.not_to change(User, :count)
      end

      it "updates user info from provider" do
        auth_hash.info.name = "Dr. Murilo Souza"
        user = User.from_omniauth(auth_hash)
        expect(user.name).to eq("Dr. Murilo Souza")
      end
    end
  end
end
