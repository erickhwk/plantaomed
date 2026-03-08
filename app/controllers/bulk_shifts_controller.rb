# frozen_string_literal: true

class BulkShiftsController < ApplicationController
  WEEKDAYS = %w[monday tuesday wednesday thursday friday saturday sunday].freeze

  def new
    @workplaces = current_user.workplaces.active.alphabetical
    @categories = current_user.categories.order(default: :desc, name: :asc)
  end

  def create
    start_date   = Date.parse(bulk_params[:start_date])
    end_date     = Date.parse(bulk_params[:end_date])
    workplace_id = bulk_params[:workplace_id]
    category_id  = bulk_params[:category_id]
    overwrite    = bulk_params[:overwrite] == "1"
    weekday_cfg  = bulk_params[:weekdays] || {}

    if end_date < start_date
      return render_error("A data fim deve ser posterior à data início.")
    end
    if (end_date - start_date).to_i > 365
      return render_error("O intervalo máximo é de 365 dias.")
    end
    if weekday_cfg.blank?
      return render_error("Selecione ao menos um dia da semana.")
    end

    created = 0
    skipped = 0
    updated = 0

    ApplicationRecord.transaction do
      (start_date..end_date).each do |date|
        day_name = WEEKDAYS[date.cwday - 1]
        cfg = weekday_cfg[day_name]
        next unless cfg.present? && cfg[:selected] == "1"

        period   = cfg[:period]
        existing = current_user.shifts.find_by(date: date, period: Shift.periods[period])

        if existing
          if overwrite
            existing.update!(workplace_id: workplace_id, category_id: category_id)
            updated += 1
          else
            skipped += 1
          end
        else
          current_user.shifts.create!(
            date: date, period: period,
            workplace_id: workplace_id, category_id: category_id
          )
          created += 1
        end
      end
    end

    parts = []
    parts << "#{created} plantão(ões) criado(s)"   if created > 0
    parts << "#{updated} atualizado(s)"             if updated > 0
    parts << "#{skipped} ignorado(s) por conflito"  if skipped > 0
    redirect_to calendar_path(start_date.year, start_date.month),
                notice: parts.join(", ") + "."

  rescue ArgumentError
    render_error("Datas inválidas. Verifique os campos e tente novamente.")
  rescue ActiveRecord::RecordInvalid => e
    render_error("Erro ao salvar: #{e.message}")
  end

  private

  def bulk_params
    params.require(:bulk_shift).permit(
      :start_date, :end_date, :workplace_id, :category_id, :overwrite,
      weekdays: WEEKDAYS.each_with_object({}) { |d, h| h[d] = [ :selected, :period ] }
    )
  end

  def render_error(message)
    @workplaces = current_user.workplaces.active.alphabetical
    @categories = current_user.categories.order(default: :desc, name: :asc)
    flash.now[:alert] = message
    render :new, status: :unprocessable_entity
  end
end
