class SessionsController < ApplicationController
  before_action :redirect_if_logged_in, only: [:new, :create]

  def new
  end

  def create
    user = User.find_by(email: params[:email].to_s.downcase)

    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      if session[:return_to].present?
        redirect_to session.delete(:return_to), notice: "Вы вошли как #{user.first_name}"
      elsif user.role.name == "admin"
        redirect_to admin_bookings_path, notice: "Вы вошли как #{user.first_name}"
      else
        redirect_to root_path, notice: "Вы вошли как #{user.first_name}"
      end
    else
      flash.now[:alert] = "Неверный email или пароль"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to login_path, notice: "Вы вышли из системы"
  end
end