class Api::V1::FavoritesController < Api::V1::ApplicationController
  after_action :verify_authorized

  def index
    authorize Favorite
    favorites = current_user.favorites.includes(:property)
    render json: favorites.as_json(
      include: {
        property: {
          methods: [:image_urls],
          only: [:id, :title, :location, :price, :bedrooms, :bathrooms, :area, :purpose, :status]
        }
      }
    ), status: :ok
  end

  def destroy
    favorite = current_user.favorites.find(params[:id])
    authorize favorite
    favorite.destroy
    head :no_content
  end
end