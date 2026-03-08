# frozen_string_literal: true

class PushSubscriptionsController < ApplicationController
  def create
    endpoint = push_subscription_params[:endpoint]
    sub = PushSubscription.find_or_initialize_by(endpoint: endpoint)
    sub.pushable = current_user
    sub.assign_attributes(push_subscription_params)
    sub.active = true

    if sub.save
      render json: { id: sub.id }, status: sub.previously_new_record? ? :created : :ok
    else
      render json: { errors: sub.errors }, status: :unprocessable_entity
    end
  end

  def destroy
    sub = current_user.push_subscriptions.find(params[:id])
    sub.destroy!
    head :no_content
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  private

  def push_subscription_params
    params.require(:push_subscription).permit(:endpoint, :p256dh_key, :auth_key, :user_agent)
  end
end
