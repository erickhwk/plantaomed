# frozen_string_literal: true

class ShiftsController < ApplicationController
  before_action :set_shift, only: [ :edit, :update, :destroy ]

  def new
    @shift = current_user.shifts.build(
      date: params[:date],
      period: params[:period]
    )
    @workplaces = current_user.workplaces.active.alphabetical
    @categories = current_user.categories.order(default: :desc, name: :asc)
  end

  def create
    @shift = current_user.shifts.build(shift_params)

    if @shift.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to calendar_path(@shift.date.year, @shift.date.month) }
      end
    else
      @workplaces = current_user.workplaces.active.alphabetical
      @categories = current_user.categories.order(default: :desc, name: :asc)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("shift_modal", partial: "shifts/form", locals: { shift: @shift }) }
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit
    @workplaces = current_user.workplaces.active.alphabetical
    @categories = current_user.categories.order(default: :desc, name: :asc)
  end

  def update
    if @shift.update(shift_params)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to calendar_path(@shift.date.year, @shift.date.month) }
      end
    else
      @workplaces = current_user.workplaces.active.alphabetical
      @categories = current_user.categories.order(default: :desc, name: :asc)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("shift_modal", partial: "shifts/form", locals: { shift: @shift }) }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    date = @shift.date
    @shift.destroy!
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to calendar_path(date.year, date.month) }
    end
  end

  private

  def set_shift
    @shift = current_user.shifts.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def shift_params
    params.require(:shift).permit(:date, :period, :workplace_id, :category_id, :notes)
  end
end
