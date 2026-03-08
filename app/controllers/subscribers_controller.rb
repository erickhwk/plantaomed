# frozen_string_literal: true

class SubscribersController < ApplicationController
  skip_before_action :require_authentication
  layout "shared"

  before_action :load_share_link

  def new
    @subscriber = @share_link.subscribers.build
  end

  def create
    @subscriber = @share_link.subscribers.build(subscriber_params)
    if @subscriber.save
      session[:subscriber_id] = @subscriber.id
      redirect_to shared_calendar_path(@share_link.token), notice: "Inscrito com sucesso!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    subscriber = @share_link.subscribers.find(params[:id])
    subscriber.destroy!
    redirect_to shared_calendar_path(@share_link.token), notice: "Inscrição cancelada."
  end

  private

  def load_share_link
    @share_link = ShareLink.find_by!(token: params[:token], active: true)
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def subscriber_params
    params.require(:subscriber).permit(:name, :email, :notify_push, :notify_email)
  end
end
