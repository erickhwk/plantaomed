# frozen_string_literal: true

require "rails_helper"

RSpec.describe "SharedCalendar", type: :request do
  let(:user) { create(:user) }
  let(:share_link) { create(:share_link, user: user) }

  describe "GET /shared/:token" do
    context "with a valid, active token" do
      it "returns success" do
        get shared_calendar_path(share_link.token)
        expect(response).to have_http_status(:ok)
      end

      it "displays the current month calendar in read-only mode" do
        shift = create(:shift, user: user, date: Date.today)
        get shared_calendar_path(share_link.token)
        expect(response.body).to include(shift.workplace.name)
        expect(response.body).not_to include("Editar")
      end
    end

    context "with a revoked token" do
      before { share_link.revoke! }

      it "returns not found" do
        get shared_calendar_path(share_link.token)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "with an invalid token" do
      it "returns not found" do
        get shared_calendar_path("invalid_token")
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
