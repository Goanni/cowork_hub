class Api::V1::NotificationsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def unread_count
    if current_user
      count = current_user.notifications.where(read: false).count
      render json: { count: count }
    else
      render json: { count: 0 }, status: :unauthorized
    end
  end
end