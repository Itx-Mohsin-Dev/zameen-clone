class Api::V1::InquiriesController < Api::V1::ApplicationController
  before_action :set_inquiry, only: [:update]
  after_action :verify_authorized, except: [:index]

  def index
    authorize Inquiry
    
    if current_user.admin?
      inquiries = Inquiry.includes(:property, :user).order(created_at: :desc)
    elsif current_user.seller?
      inquiries = Inquiry.includes(:property, :user)
                        .where(properties: { user_id: current_user.id })
                        .order(created_at: :desc)
    else
      inquiries = current_user.inquiries.includes(:property).order(created_at: :desc)
    end
    
    render json: inquiries.as_json(
      include: {
        property: {
          methods: [:image_urls],
          only: [:id, :title, :location, :price, :purpose, :status]
        },
        user: {
          only: [:id, :email, :name, :phone]
        }
      }
    ), status: :ok
  end

  def update
    authorize @inquiry
    if @inquiry.update(inquiry_status_params)
      render json: @inquiry, status: :ok
    else
      render json: { errors: @inquiry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_inquiry
    @inquiry = Inquiry.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Inquiry not found" }, status: :not_found
  end

  def inquiry_status_params
    params.require(:inquiry).permit(:status)
  end
end