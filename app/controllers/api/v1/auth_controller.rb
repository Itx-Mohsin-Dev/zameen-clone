class Api::V1::AuthController < Api::V1::ApplicationController
  # skip_before_action :authenticate_user!, only: [:register, :login]

  def register
    user = User.new(user_params)
    user.role = user_params[:role] || 2
    
    if user.save
      token = generate_token(user)
      render json: {
        status: "success",
        message: "User Created Successfully",
        data: {
          user: user.as_json(only: [ :id, :email, :role ]),
          token: token
        }
      }, status: :created
    else
      render json: {
        status: "error",
        errors: user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def login
    user = User.find_by(email: params[:email])
    
    if user&.valid_password?(params[:password])
      token = generate_token(user)
      render json: {
        status: "success",
        message: "Logged in successfully",
        data: {
          user: user.as_json(only: [ :id, :email, :role ]),
          token: token
        }
      }, status: :ok
    else
      render json: {
        status: "error",
        message: "Invalid email or password"
      }, status: :unauthorized
    end
  end

  def profile
      render json: {
        status: "success",
        data: {
          user: current_user.as_json(only: [ :id, :email, :role, :name, :phone ])
        }
      }, status: :ok
  end

  def update_profile
    if current_user.update(profile_params)
      render json: {
        status: "success",
        message: "Profile updated successfully",
        data: {
          user: current_user.as_json(only: [ :id, :email, :role, :name, :phone ])
        }
      }, status: :ok
    else
      render json: {
        status: "error",
        errors: current_user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def profile_params
    params.require(:user).permit(:name, :phone, :email)
  end

  def logout
    render json: {
      status: "success",
      message: "Logged out successfully"
    }, status: :ok
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end

  def profile_params
    params.require(:user).permit(:name, :phone, :email)
  end

  def generate_token(user)
    Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first
  end
end