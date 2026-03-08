# frozen_string_literal: true

require "rails_helper"

RSpec.describe Subscriber, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:share_link) }
    it { is_expected.to have_many(:push_subscriptions).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:subscriber) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to allow_value("test@example.com").for(:email) }
    it { is_expected.not_to allow_value("invalid").for(:email) }
    it { is_expected.to validate_uniqueness_of(:email).scoped_to(:share_link_id) }
  end

  describe "notification preferences" do
    it "defaults to push enabled, email disabled" do
      subscriber = build(:subscriber)
      expect(subscriber.notify_push).to be true
      expect(subscriber.notify_email).to be false
    end
  end
end
