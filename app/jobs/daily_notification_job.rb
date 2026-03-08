# frozen_string_literal: true

class DailyNotificationJob < ApplicationJob
  queue_as :default

  def perform
    tomorrow = Date.tomorrow
    user = User.first
    return unless user

    tomorrow_shifts = user.shifts.for_date(tomorrow).includes(:workplace, :category)

    notify_recipient(user, tomorrow, tomorrow_shifts) if user.notify_self?

    user.share_links.where(active: true).includes(subscribers: :push_subscriptions).each do |link|
      link.subscribers.each do |subscriber|
        notify_subscriber(subscriber, tomorrow, tomorrow_shifts)
      end
    end
  end

  private

  def notify_recipient(user, date, shifts)
    payload = build_payload(user.name, date, shifts)

    if user.notify_push?
      user.push_subscriptions.active.each do |sub|
        begin
          WebPushService.new(sub).send_notification(payload)
        rescue => e
          Rails.logger.error "Push failed for user #{user.id}: #{e.message}"
          notify_by_email(user.email, user.name, date, shifts) if user.notify_email?
        end
      end
    end

    notify_by_email(user.email, user.name, date, shifts) if user.notify_email?
  end

  def notify_subscriber(subscriber, date, shifts)
    payload = build_payload(subscriber.name, date, shifts)

    if subscriber.notify_push?
      subscriber.push_subscriptions.active.each do |sub|
        begin
          WebPushService.new(sub).send_notification(payload)
        rescue => e
          Rails.logger.error "Push failed for subscriber #{subscriber.id}: #{e.message}"
          notify_by_email(subscriber.email, subscriber.name, date, shifts) if subscriber.notify_email?
        end
      end
    end

    notify_by_email(subscriber.email, subscriber.name, date, shifts) if subscriber.notify_email?
  end

  def build_payload(name, date, shifts)
    if shifts.any?
      parts = []
      day_shift = shifts.find { |s| s.period == "day" }
      night_shift = shifts.find { |s| s.period == "night" }
      parts << "Dia — #{day_shift.workplace.name}" if day_shift
      parts << "Noite — #{night_shift.workplace.name}" if night_shift
      {
        title: "PlantãoMed",
        body: "Amanhã: #{parts.join(', ')}",
        icon: "/icon.png",
        url: "/"
      }
    else
      {
        title: "PlantãoMed",
        body: "Amanhã (#{I18n.l(date, format: :short)}) é folga.",
        icon: "/icon.png",
        url: "/"
      }
    end
  end

  def notify_by_email(email, name, date, shifts)
    if shifts.any?
      NotificationMailer.daily_shifts(email: email, name: name, date: date, shifts: shifts).deliver_later
    else
      NotificationMailer.daily_day_off(email: email, name: name, date: date).deliver_later
    end
  end
end
