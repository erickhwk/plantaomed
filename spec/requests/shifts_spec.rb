# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Shifts", type: :request do
  let(:user) { create(:user) }
  let(:workplace) { create(:workplace, user: user) }
  let(:category) { user.categories.find_by(default: true) }

  before { sign_in(user) }

  describe "POST /shifts" do
    let(:valid_params) do
      {
        shift: {
          date: "2026-03-15",
          period: "day",
          workplace_id: workplace.id,
          category_id: category.id,
          notes: "19h-23h, cobrindo Letícia"
        }
      }
    end

    it "creates a shift and responds with turbo_stream" do
      expect {
        post shifts_path, params: valid_params,
             headers: { "Accept" => "text/vnd.turbo-stream.html" }
      }.to change(Shift, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    end

    it "rejects duplicate period on the same day" do
      create(:shift, user: user, date: "2026-03-15", period: :day, workplace: workplace, category: category)

      expect {
        post shifts_path, params: valid_params
      }.not_to change(Shift, :count)
    end

    it "allows creating both day and night shifts on the same date" do
      create(:shift, user: user, date: "2026-03-15", period: :day, workplace: workplace, category: category)

      night_params = valid_params.deep_merge(shift: { period: "night" })
      expect {
        post shifts_path, params: night_params
      }.to change(Shift, :count).by(1)
    end
  end

  describe "PATCH /shifts/:id" do
    let(:shift) { create(:shift, user: user, workplace: workplace, category: category) }

    it "updates the shift" do
      new_workplace = create(:workplace, user: user, name: "Novo Local")
      patch shift_path(shift), params: {
        shift: { workplace_id: new_workplace.id }
      }
      expect(shift.reload.workplace).to eq(new_workplace)
    end

    it "does not allow updating another user's shift" do
      other_user = create(:user, email: "other@example.com",
                          uid: "other_uid")
      other_shift = create(:shift, user: other_user)

      patch shift_path(other_shift), params: {
        shift: { notes: "hacked" }
      }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /shifts/:id" do
    it "destroys the shift" do
      shift = create(:shift, user: user, workplace: workplace, category: category)
      expect {
        delete shift_path(shift)
      }.to change(Shift, :count).by(-1)
    end
  end
end
