# frozen_string_literal: true

require "rails_helper"

RSpec.describe Shift, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:workplace) }
    it { is_expected.to belong_to(:category) }
  end

  describe "validations" do
    subject { build(:shift) }

    it { is_expected.to validate_presence_of(:date) }
    it { is_expected.to validate_presence_of(:period) }
    it { is_expected.to define_enum_for(:period).with_values(day: 0, night: 1) }

    it "validates uniqueness of date scoped to user and period" do
      existing = create(:shift)
      duplicate = build(:shift,
        user: existing.user,
        date: existing.date,
        period: existing.period
      )
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:date]).to include(
        "já possui um plantão neste período"
      )
    end

    it "allows same date with different periods" do
      existing = create(:shift, period: :day)
      other = build(:shift,
        user: existing.user,
        date: existing.date,
        period: :night
      )
      expect(other).to be_valid
    end

    it "validates notes length (max 500 chars)" do
      shift = build(:shift, notes: "a" * 501)
      expect(shift).not_to be_valid
    end

    it "allows notes up to 500 chars" do
      shift = build(:shift, notes: "a" * 500)
      expect(shift).to be_valid
    end
  end

  describe "scopes" do
    describe ".for_month" do
      it "returns shifts within the given month" do
        march_shift = create(:shift, date: Date.new(2026, 3, 15))
        april_shift = create(:shift, date: Date.new(2026, 4, 1))

        result = Shift.for_month(2026, 3)
        expect(result).to include(march_shift)
        expect(result).not_to include(april_shift)
      end
    end

    describe ".for_date" do
      it "returns shifts for the given date" do
        today_shift = create(:shift, date: Date.today)
        tomorrow_shift = create(:shift, date: Date.tomorrow)

        expect(Shift.for_date(Date.today)).to include(today_shift)
        expect(Shift.for_date(Date.today)).not_to include(tomorrow_shift)
      end
    end

    describe ".chronological" do
      it "orders by date asc then period asc (day before night)" do
        night = create(:shift, date: Date.today, period: :night)
        day = create(:shift, date: Date.today, period: :day,
                     user: night.user)

        expect(Shift.chronological).to eq([ day, night ])
      end
    end
  end
end
