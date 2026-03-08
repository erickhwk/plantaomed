# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PWA", type: :request do
  describe "GET /manifest" do
    it "returns the web app manifest as JSON" do
      get pwa_manifest_path

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/json")

      manifest = JSON.parse(response.body)
      expect(manifest["name"]).to eq("PlantãoMed")
      expect(manifest["display"]).to eq("standalone")
      expect(manifest["start_url"]).to eq("/")
      expect(manifest["icons"]).to be_present
    end
  end

  describe "GET /service-worker" do
    it "returns JavaScript" do
      get pwa_service_worker_path

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("javascript")
    end

    it "includes push event handler" do
      get pwa_service_worker_path
      expect(response.body).to include("push")
    end
  end
end
