class NotifyUserJob < ApplicationJob
  queue_as :default

  def perform(booking_id)
    booking = Booking.find_by(id: booking_id)
    return unless booking

    Notification.create!(
      user_id: booking.user_id,
      booking_id: booking.id,
      message: "Ваша бронь на #{booking.workspace.name} успешно создана.",
      read: false
    )
  end
end