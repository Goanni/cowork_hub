class NotificationsController < ApplicationController
  before_action :require_login

  def index
    @notifications = current_user.notifications.order(created_at: :desc)
    @notifications.where(read: false).update_all(read: true)
  end

  def show
    @notification = current_user.notifications.find(params[:id])
    @notification.update(read: true) if !@notification.read
  end
end