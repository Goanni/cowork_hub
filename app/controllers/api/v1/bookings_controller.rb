class Api::V1::BookingsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def index
    @bookings = Booking.includes(:workspace, :user).where(status: %w[pending confirmed]).order(start_time: :asc).limit(50)

    render json: @bookings.map { |booking|
      {
        id: booking.id,
        user_email: booking.user.email,
        workspace: booking.workspace.name,
        start_time: booking.start_time,
        end_time: booking.end_time,
        total_price: booking.total_price,
        status: booking.status
      }
    }
  end
end