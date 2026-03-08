# frozen_string_literal: true

class WebPushService
  def initialize(push_subscription)
    @push_subscription = push_subscription
  end

  def send_notification(payload)
    WebPush.payload_send(
      message: payload.to_json,
      endpoint: @push_subscription.endpoint,
      p256dh: @push_subscription.p256dh_key,
      auth: @push_subscription.auth_key,
      vapid: {
        public_key:  Rails.application.credentials.dig(:vapid, :public_key),
        private_key: Rails.application.credentials.dig(:vapid, :private_key),
        subject: "mailto:#{Rails.application.credentials.dig(:vapid, :subject) || 'admin@plantaomed.app'}"
      }
    )
  rescue WebPush::ExpiredSubscription, WebPush::InvalidSubscription
    @push_subscription.deactivate!
  end
end
