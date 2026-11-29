class Admin::UsersController < ApplicationController
  before_action :require_admin

  def index
    @users = User.includes(:role).order(:id)
    @new_admin = User.new
  end

  def create
    @new_admin = User.new(user_params)
    @new_admin.role = Role.find_by(name: "admin")

    if @new_admin.save
      redirect_to admin_users_path, notice: "Сотрудник #{@new_admin.first_name} успешно создан"
    else
      @users = User.includes(:role).order(:id)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @user = User.find(params[:id])

    if @user == current_user
      redirect_to admin_users_path, alert: "Вы не можете удалить самого себя"
      return
    end

    # нельзя удалить главного администратора (хозяина)
    # Предполагаем, что хозяин - это первый созданный пользователь (id = 1)
    if @user.id == 1
      redirect_to admin_users_path, alert: "Вы не можете удалить главного администратора системы"
      return
    end

    if @user.role.name == "admin" && User.joins(:role).where(roles: { name: "admin" }).count == 1
      redirect_to admin_users_path, alert: "Нельзя удалить единственного администратора"
      return
    end

    @user.destroy
    redirect_to admin_users_path, notice: "Учетная запись удалена"
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name, :phone)
  end
end