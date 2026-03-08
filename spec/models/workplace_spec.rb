# frozen_string_literal: true

require "rails_helper"

RSpec.describe Workplace, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:shifts) }
  end

  describe "validations" do
    subject { build(:workplace) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:user_id).case_insensitive }
  end

  describe "scopes" do
    describe ".active" do
      it "returns only active workplaces" do
        active = create(:workplace, active: true)
        inactive = create(:workplace, active: false, user: active.user)

        expect(Workplace.active).to include(active)
        expect(Workplace.active).not_to include(inactive)
      end
    end

    describe ".alphabetical" do
      it "orders workplaces by name" do
        user = create(:user)
        b = create(:workplace, name: "Brigadeiro", user: user)
        a = create(:workplace, name: "ABC", user: user)

        expect(Workplace.alphabetical).to eq([ a, b ])
      end
    end
  end

  describe "#deactivate!" do
    it "sets active to false instead of destroying" do
      workplace = create(:workplace)
      workplace.deactivate!
      expect(workplace.reload.active).to be false
    end
  end
end
