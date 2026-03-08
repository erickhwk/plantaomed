# frozen_string_literal: true

require "rails_helper"

RSpec.describe ShareLink, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:subscribers).dependent(:destroy) }
  end

  describe "validations" do
    subject { create(:share_link) }

    it { is_expected.to validate_presence_of(:token) }
    it { is_expected.to validate_uniqueness_of(:token) }
  end

  describe "token generation" do
    it "generates a unique token before validation on create" do
      link = build(:share_link, token: nil)
      link.valid?
      expect(link.token).to be_present
      expect(link.token.length).to be >= 16
    end
  end

  describe "#revoke!" do
    it "sets active to false" do
      link = create(:share_link)
      link.revoke!
      expect(link.reload.active).to be false
    end

    it "does not delete associated subscribers" do
      link = create(:share_link)
      create(:subscriber, share_link: link)
      link.revoke!
      expect(link.subscribers.count).to eq(1)
    end
  end
end
