class Api::V1::Admin::UsersController < Api::V1::ApplicationController
  before_action :authorize_admin!

  def index
    users = User.all
    render json: users.as_json(only: [:id, :email, :name, :phone, :role]), status: :ok
  end

  def update
    user = User.find(params[:id])
    if user.update(user_params)
      render json: user.as_json(only: [:id, :email, :name, :phone, :role]), status: :ok
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    user = User.find(params[:id])
    if user.destroy
      render json: { message: "User deleted" }, status: :ok
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def authorize_admin!
    unless current_user&.admin?
      render json: { error: "Unauthorized" }, status: :forbidden
    end
  end

  def user_params
    params.require(:user).permit(:role)
  end
end