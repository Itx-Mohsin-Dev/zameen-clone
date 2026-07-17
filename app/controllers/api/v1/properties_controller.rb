class Api::V1::PropertiesController < Api::V1::ApplicationController
  before_action :set_property, only: [:show, :update, :destroy, :favorite, :unfavorite, :inquiry]
  before_action :authorize_property_owner!, only: [:update, :destroy]
  after_action :verify_authorized, except: [:index, :show, :search, :location_suggestions, :trending]

  def index
    properties = policy_scope(Property).approved.order(created_at: :desc)
    render json: properties.map { |property| property_json(property) }, status: :ok
  end

  def my_listings
    authorize Property
    properties = current_user.properties.order(created_at: :desc)
    render json: properties.map { |property| property_json(property) }, status: :ok
  end

  def show
    authorize @property
    @property.increment!(:views_count)
    render json: property_json(@property), status: :ok
  end

  def create
    property = current_user.properties.new(property_params.except(:images))
    authorize property

    if params[:property][:images].present?
      params[:property][:images].each do |image|
        property.images.attach(image)
      end
    end

    if property.save
      render json: property_json(property), status: :created
    else
      render json: { errors: property.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    authorize @property

    if params[:property][:images].present?
      @property.images.purge
      params[:property][:images].each do |image|
        @property.images.attach(image)
      end
    end

    if @property.update(property_params.except(:images))
      render json: property_json(@property), status: :ok
    else
      render json: { errors: @property.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @property
    
    if @property.destroy
      render json: {
        status: "success",
        message: "Property deleted successfully"
      }, status: :ok
    else
      render json: {
        status: "error",
        errors: @property.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def favorite
    authorize @property, :favorite?
    favorite = current_user.favorites.find_or_create_by(property: @property)
    
    if favorite.persisted?
      render json: { message: "Property favorited" }, status: :created
    else
      render json: { errors: favorite.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def unfavorite
    authorize @property, :favorite?
    favorite = current_user.favorites.find_by(property: @property)
    
    if favorite&.destroy
      render json: { message: "Property unfavorited" }, status: :ok
    else
      render json: { error: "Favorite not found" }, status: :not_found
    end
  end

  def inquiry
    authorize @property, :inquiry?
    inquiry = @property.inquiries.new(inquiry_params.merge(user: current_user))
    
    if inquiry.save
      render json: inquiry, status: :created
    else
      render json: { errors: inquiry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def search
    properties = policy_scope(Property).approved.ransack(params[:q]).result
    if params[:purpose].present?
      properties = properties.where(purpose: params[:purpose])
    end
    render json: properties.map { |property| property_json(property) }, status: :ok
  end

  def location_suggestions
    skip_authorization
    query = params[:query].to_s.strip
    return render json: [] if query.blank?

    suggestions = Property.approved
                          .where("location ILIKE ?", "%#{query}%")
                          .distinct
                          .pluck(:location)
                          .first(10)

    render json: suggestions
  end

  def city_suggestions
    skip_authorization
    cities = Property.approved.distinct.pluck(:city).compact.sort
    render json: cities
  end

  def trending
    skip_authorization
    properties = Property.approved
                         .where.not(views_count: nil)
                         .order(views_count: :desc)
                         .limit(5)
    
    render json: properties.map { |property| property_json(property) }, status: :ok
  end

  private

  def set_property
    @property = Property.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Property not found" }, status: :not_found
  end

  def authorize_property_owner!
    unless current_user.admin? || @property.user == current_user
      render json: { error: "You are not authorized to perform this action" }, status: :forbidden
    end
  end

  def property_params
    params.require(:property).permit(
      :title, :description, :location, :city, 
      :price, :property_type, :purpose, :area, :bedrooms, :bathrooms,
      images: []
    ).tap do |p|
      p[:property_type] = p[:property_type].to_i if p[:property_type].present?
      p[:purpose] = p[:purpose].to_i if p[:purpose].present?
      p[:bedrooms] = p[:bedrooms].to_i if p[:bedrooms].present?
      p[:bathrooms] = p[:bathrooms].to_i if p[:bathrooms].present?
      p[:area] = p[:area].to_f if p[:area].present?
      p[:price] = p[:price].to_f if p[:price].present?
    end
  end

  def inquiry_params
    params.require(:inquiry).permit(:message)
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
      image_urls: property.image_urls,
      user: property.user.as_json(only: [:id, :name, :email, :phone])
    }
  end
end