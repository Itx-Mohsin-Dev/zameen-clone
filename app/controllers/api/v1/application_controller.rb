class Api::V1::ApplicationController < ActionController::API
  include Devise::Controllers::Helpers
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def current_user
    token = request.headers['Authorization']&.split(' ')&.last
    return unless token
    
    payload = JWT.decode(token, Rails.application.credentials.secret_key_base, true, algorithm: 'HS256').first
    
    if JwtBlacklist.exists?(jti: payload['jti'])
      return nil
    end
    
    User.find(payload['sub'])
  rescue JWT::DecodeError
    nil
  end

  def authenticate_user!
    return if controller_name == 'auth' && action_name.in?(%w[register login])
    return if current_user
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def user_not_authorized
    render json: { error: "You are not authorized to perform this action" }, status: :forbidden
  end

  def pundit_user
    current_user
  end
end