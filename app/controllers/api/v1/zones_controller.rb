class Api::V1::ZonesController < ApplicationController
  # Для API обычно отключают проверку CSRF-токена, но мы оставим, так как у нас нет POST-запросов в этом контроллере
  skip_before_action :verify_authenticity_token, only: [:index, :show]

  def index
    @zones = Zone.includes(:zone_type).order(:name)
    
    render json: @zones.map { |zone|
      {
        id: zone.id,
        name: zone.name,
        zone_type: zone.zone_type.name,
        capacity: zone.capacity,
        description: zone.description
      }
    }
  end

  def show
    @zone = Zone.find(params[:id])
    
    render json: {
      id: @zone.id,
      name: @zone.name,
      zone_type: @zone.zone_type.name,
      capacity: @zone.capacity,
      description: @zone.description,
      workspaces: @zone.workspaces.map { |ws|
        {
          id: ws.id,
          name: ws.name,
          type: ws.type,
          capacity: ws.capacity
        }
      }
    }
  end
end