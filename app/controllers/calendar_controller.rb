# frozen_string_literal: true

class CalendarController < ApplicationController
  def index
    today = Date.today
    redirect_to calendar_path(today.year, today.month)
  end

  def show
    year  = params[:year]&.to_i  || Date.today.year
    month = params[:month]&.to_i || Date.today.month

    unless (1..12).include?(month) && (2000..2100).include?(year)
      redirect_to root_path, alert: "Período inválido." and return
    end

    @year  = year
    @month = month
    @date  = Date.new(year, month)
    @shifts = current_user.shifts
                          .for_month(year, month)
                          .includes(:workplace, :category)
                          .chronological
    @shifts_by_date = @shifts.group_by { |s| [ s.date, s.period ] }
    @workplaces = current_user.workplaces.active.alphabetical
    @categories = current_user.categories.order(default: :desc, name: :asc)
  end
end
