# Preview all emails at http://localhost:3000/rails/mailers/notification_mailer_mailer
class NotificationMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/notification_mailer_mailer/daily_shifts
  def daily_shifts
    NotificationMailer.daily_shifts
  end

  # Preview this email at http://localhost:3000/rails/mailers/notification_mailer_mailer/daily_day_off
  def daily_day_off
    NotificationMailer.daily_day_off
  end

end
