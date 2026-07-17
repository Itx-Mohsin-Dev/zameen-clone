class JwtBlacklist < ApplicationRecord
  self.table_name = 'jwt_blacklists'

  def self.revoke_jwt(payload, user)
    create!(jti: payload['jti'], exp: Time.at(payload['exp']))
  end

  def self.jwt_revoked?(payload, user)
    exists?(jti: payload['jti'])
  end
end