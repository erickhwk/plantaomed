# frozen_string_literal: true

class PwaController < ApplicationController
  skip_before_action :require_authentication
  skip_forgery_protection

  def manifest
    render json: {
      name: "PlantãoMed",
      short_name: "PlantãoMed",
      description: "Agenda digital de plantões médicos",
      start_url: "/",
      display: "standalone",
      background_color: "#ffffff",
      theme_color: "#1d4ed8",
      lang: "pt-BR",
      icons: [
        { src: "/icon-192.png", sizes: "192x192", type: "image/png" },
        { src: "/icon-512.png", sizes: "512x512", type: "image/png" }
      ]
    }
  end

  def service_worker
    render "pwa/service_worker", formats: [ :js ], layout: false, content_type: "application/javascript"
  end
end
