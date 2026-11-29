class Admin::WorkspacesController < ApplicationController
  before_action :require_admin

  def new
    @zone = Zone.find(params[:zone_id])
    @workspace = @zone.workspaces.new
  end

  def create
    @zone = Zone.find(params[:zone_id])
    @workspace = @zone.workspaces.new(workspace_params)

    if @workspace.save
      rate_types = RateType.all
      rate_types.each do |rt|
        price = case rt.name
                when "Час" then 150
                when "День" then 800
                when "Неделя" then 4500
                when "Месяц" then 15000
                when "Полгода" then 80000
                else 1000
                end
        Rate.create!(workspace: @workspace, rate_type: rt, price: price)
      end
      redirect_to admin_zones_path, notice: "Рабочее место добавлено"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @workspace = Workspace.find(params[:id])
  end

  def update
    @workspace = Workspace.find(params[:id])
    if @workspace.update(workspace_params)
      redirect_to admin_zones_path, notice: "Информация о месте обновлена"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def workspace_params
    params.require(:workspace).permit(:name, :type, :capacity, :description)
  end
end