class Api::V1::Admin::PropertiesController < Api::V1::ApplicationController
  before_action :authorize_admin!
  before_action :set_property, only: [:update, :destroy]

  def index
    properties = Property.all.order(created_at: :desc)
    render json: properties.map { |p| property_json(p) }, status: :ok
  end

  def update
    if @property.update(property_params)
      render json: property_json(@property), status: :ok
    else
      render json: { errors: @property.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @property.destroy
    render json: { message: "Property deleted" }, status: :ok
  end

  private

  def authorize_admin!
    unless current_user&.admin?
      render json: { error: "Unauthorized" }, status: :forbidden
    end
  end

  def set_property
    @property = Property.find(params[:id])
  end

  def property_params
    params.require(:property).permit(:status)
  end

  def property_json(property)
    {
      id: property.id,
      title: property.title,
      description: property.description,
      location: property.location,
      city: property.city,
      price: property.price.to_s,
      property_type: property.property_type,
      bedrooms: property.bedrooms,
      bathrooms: property.bathrooms,
      area: property.area.to_s,
      status: property.status,
      purpose: property.purpose,
      views_count: property.views_count,
      user_id: property.user_id,
      created_at: property.created_at,
      updated_at: property.updated_at,
      image_urls: property.image_urls
    }
  end
end