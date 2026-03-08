# frozen_string_literal: true

class NotificationMailer < ApplicationMailer
  def daily_shifts(email:, name:, date:, shifts:)
    @name = name
    @date = date
    @shifts = shifts
    formatted_date = I18n.l(date, format: :long)
    mail to: email, subject: "PlantãoMed — Seus plantões de amanhã (#{formatted_date})"
  end

  def daily_day_off(email:, name:, date:)
    @name = name
    @date = date
    formatted_date = I18n.l(date, format: :long)
    mail to: email, subject: "PlantãoMed — Amanhã (#{formatted_date}) é folga!"
  end
end
