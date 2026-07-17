class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtBlacklist

  after_initialize :set_defaults, if: :new_record?

  enum :role, admin: 0, seller: 1, buyer: 2
  enum :user_type, individual: 0, agency: 1

  has_many :properties, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :inquiries, dependent: :destroy

  private

  def set_defaults
    self.role ||= 2
    self.user_type ||= 0
  end
end