# frozen_string_literal: true

class WorkplacesController < ApplicationController
  before_action :set_workplace, only: [ :edit, :update ]

  def index
    @workplaces = current_user.workplaces.alphabetical
  end

  def new
    @workplace = current_user.workplaces.build
  end

  def create
    @workplace = current_user.workplaces.build(workplace_params)
    if @workplace.save
      redirect_to workplaces_path, notice: "Local criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @workplace.update(workplace_params)
      redirect_to workplaces_path, notice: "Local atualizado com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_workplace
    @workplace = current_user.workplaces.find(params[:id])
  end

  def workplace_params
    params.require(:workplace).permit(:name, :color, :active)
  end
end
