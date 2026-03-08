# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Calendar", type: :request do
  let(:user) { create(:user) }

  before { sign_in(user) }

  describe "GET /" do
    it "redirects to the current month calendar" do
      get root_path
      today = Date.today
      expect(response).to redirect_to(calendar_path(today.year, today.month))
    end
  end

  describe "GET /calendar/:year/:month" do
    it "returns success" do
      get calendar_path(2026, 3)
      expect(response).to have_http_status(:ok)
    end

    it "displays shifts for the requested month" do
      shift = create(:shift, user: user, date: Date.new(2026, 3, 15))

      get calendar_path(2026, 3)
      expect(response.body).to include(shift.workplace.name)
    end

    it "does not display shifts from other months" do
      april_shift = create(:shift, user: user, date: Date.new(2026, 4, 1))

      get calendar_path(2026, 3)
      expect(response.body).not_to include(april_shift.workplace.name)
    end

    it "handles invalid month gracefully" do
      get calendar_path(2026, 13)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "unauthenticated access" do
    before { sign_out }

    it "redirects to login" do
      get calendar_path(2026, 3)
      expect(response).to redirect_to(login_path)
    end
  end
end
