class Admin::ZonesController < ApplicationController
  before_action :require_admin

  def index
    @zones = Zone.includes(:zone_type).order(:name)
  end

  def new
    @zone = Zone.new
  end

  def create
    @zone = Zone.new(zone_params)
    if @zone.save
      redirect_to admin_zones_path, notice: "Зона успешно создана"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @zone = Zone.find(params[:id])
  end

  def update
    @zone = Zone.find(params[:id])
    if @zone.update(zone_params)
      redirect_to admin_zones_path, notice: "Зона обновлена"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def zone_params
    params.require(:zone).permit(:name, :description, :capacity, :zone_type_id)
  end
end