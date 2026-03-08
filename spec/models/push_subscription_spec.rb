# frozen_string_literal: true

require "rails_helper"

RSpec.describe PushSubscription, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:pushable) }
  end

  describe "validations" do
    subject { build(:push_subscription) }

    it { is_expected.to validate_presence_of(:endpoint) }
    it { is_expected.to validate_presence_of(:p256dh_key) }
    it { is_expected.to validate_presence_of(:auth_key) }
    it { is_expected.to validate_uniqueness_of(:endpoint) }
  end

  describe "polymorphic association" do
    it "can belong to a User" do
      user = create(:user)
      sub = create(:push_subscription, pushable: user)
      expect(sub.pushable).to eq(user)
      expect(user.push_subscriptions).to include(sub)
    end

    it "can belong to a Subscriber" do
      subscriber = create(:subscriber)
      sub = create(:push_subscription, pushable: subscriber)
      expect(sub.pushable).to eq(subscriber)
      expect(subscriber.push_subscriptions).to include(sub)
    end
  end

  describe "scopes" do
    describe ".active" do
      it "returns only active subscriptions" do
        active = create(:push_subscription, active: true)
        inactive = create(:push_subscription, active: false)

        expect(PushSubscription.active).to include(active)
        expect(PushSubscription.active).not_to include(inactive)
      end
    end
  end

  describe "#deactivate!" do
    it "marks the subscription as inactive" do
      sub = create(:push_subscription)
      sub.deactivate!
      expect(sub.reload.active).to be false
    end
  end
end
