# frozen_string_literal: true

class SubscriberPushSubscriptionsController < ApplicationController
  skip_before_action :require_authentication

  before_action :load_subscriber

  def create
    endpoint = push_params[:endpoint]
    sub = PushSubscription.find_or_initialize_by(endpoint: endpoint)
    sub.pushable = @subscriber
    sub.assign_attributes(push_params)
    sub.active = true
    sub.save!
    render json: { id: sub.id }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors }, status: :unprocessable_entity
  end

  def destroy
    sub = @subscriber.push_subscriptions.find(params[:id])
    sub.destroy!
    head :no_content
  end

  private

  def load_subscriber
    share_link = ShareLink.find_by!(token: params[:token], active: true)
    @subscriber = share_link.subscribers.find(session[:subscriber_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def push_params
    params.require(:push_subscription).permit(:endpoint, :p256dh_key, :auth_key, :user_agent)
  end
end
