class Admin::BookingsController < ApplicationController
  before_action :require_admin

  def index
    @bookings = Booking.includes(:user, :workspace).order(created_at: :desc)
  end

  def update
    @booking = Booking.find(params[:id])
    new_status = params[:status]
    
    if @booking.update(status: new_status)
      BookingStatusHistory.create!(booking: @booking, status: @booking.status, changed_at: Time.current)
      message = case new_status
                when "confirmed" then "Ваша бронь №#{@booking.id} на #{@booking.workspace.name} подтверждена."
                when "cancelled" then "Ваша бронь №#{@booking.id} на #{@booking.workspace.name} отменена администратором."
                when "completed" then "Ваша бронь №#{@booking.id} на #{@booking.workspace.name} завершена. Спасибо, что были с нами!"
                else "Статус вашей брони №#{@booking.id} изменен на #{@booking.status_ru}."
                end
                
      Notification.create!(
        user: @booking.user,
        booking: @booking,
        message: message,
        read: false
      )

      redirect_to admin_bookings_path, notice: "Статус брони обновлен"
    else
      redirect_to admin_bookings_path, alert: "Не удалось обновить статус"
    end
  end
end