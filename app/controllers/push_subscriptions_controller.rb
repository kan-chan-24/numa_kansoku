class PushSubscriptionsController < ApplicationController
  skip_forgery_protection only: :create

  def create
    sub = PushSubscription.find_or_initialize_by(endpoint: params[:endpoint].to_s)
    sub.assign_attributes(user: current_user, p256dh: params.dig(:keys, :p256dh), auth: params.dig(:keys, :auth))
    sub.save ? head(:ok) : head(:unprocessable_entity)
  end
end
