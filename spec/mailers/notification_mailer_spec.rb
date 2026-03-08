# frozen_string_literal: true

require "rails_helper"

RSpec.describe NotificationMailer, type: :mailer do
  let(:user) { create(:user) }

  describe "#daily_shifts" do
    let(:workplace) { create(:workplace, user: user) }
    let(:category) { user.categories.first }
    let(:shifts) do
      [
        create(:shift, user: user, date: Date.tomorrow, period: :day,
               workplace: workplace, category: category),
        create(:shift, user: user, date: Date.tomorrow, period: :night,
               workplace: create(:workplace, user: user, name: "Lefort"), category: category)
      ]
    end

    let(:mail) do
      described_class.daily_shifts(
        email: user.email,
        name: user.name,
        date: Date.tomorrow,
        shifts: shifts
      )
    end

    it "sends to the correct recipient" do
      expect(mail.to).to eq([ user.email ])
    end

    it "includes the date in the subject" do
      formatted = I18n.l(Date.tomorrow, format: :long)
      expect(mail.subject).to include(formatted)
    end

    it "includes workplace names in the body" do
      shifts.each do |shift|
        expect(mail.body.encoded).to include(shift.workplace.name)
      end
    end

    it "includes period labels" do
      expect(mail.body.encoded).to include("Dia")
      expect(mail.body.encoded).to include("Noite")
    end

    it "includes notes when present" do
      shifts.first.update!(notes: "19h-23h")
      expect(mail.body.encoded).to include("19h-23h")
    end
  end

  describe "#daily_day_off" do
    let(:mail) do
      described_class.daily_day_off(
        email: user.email,
        name: user.name,
        date: Date.tomorrow
      )
    end

    it "includes 'folga' in the body" do
      expect(mail.body.encoded).to include("folga")
    end
  end
end
