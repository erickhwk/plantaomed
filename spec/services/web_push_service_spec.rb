# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebPushService do
  let(:push_subscription) { create(:push_subscription) }

  describe "#send_notification" do
    let(:payload) do
      {
        title: "PlantãoMed",
        body: "Amanhã: Dia — Grajaú, Noite — Lefort",
        icon: "/icon-192.png",
        url: "/calendar/2026/3"
      }
    end

    it "sends a web push notification" do
      service = described_class.new(push_subscription)

      expect(WebPush).to receive(:payload_send).with(
        hash_including(
          message: payload.to_json,
          endpoint: push_subscription.endpoint,
          p256dh: push_subscription.p256dh_key,
          auth: push_subscription.auth_key
        )
      )

      service.send_notification(payload)
    end

    context "when subscription is expired (410 Gone)" do
      it "deactivates the subscription" do
        service = described_class.new(push_subscription)
        fake_response = double("response", body: "Gone", code: "410")

        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::ExpiredSubscription.new(fake_response, "Gone"))

        service.send_notification(payload)
        expect(push_subscription.reload.active).to be false
      end
    end

    context "when subscription is invalid (404)" do
      it "deactivates the subscription" do
        service = described_class.new(push_subscription)
        fake_response = double("response", body: "Not Found", code: "404")

        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::InvalidSubscription.new(fake_response, "Not Found"))

        service.send_notification(payload)
        expect(push_subscription.reload.active).to be false
      end
    end
  end
end
