# frozen_string_literal: true

class SharedCalendarController < ApplicationController
  skip_before_action :require_authentication

  def show
    @share_link = ShareLink.find_by!(token: params[:token], active: true)
    @user = @share_link.user

    year  = params[:year]&.to_i  || Date.today.year
    month = params[:month]&.to_i || Date.today.month

    @year  = year
    @month = month
    @date  = Date.new(year, month)
    @shifts = @user.shifts
                   .for_month(year, month)
                   .includes(:workplace, :category)
                   .chronological
    @shifts_by_date = @shifts.group_by { |s| [ s.date, s.period ] }
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
