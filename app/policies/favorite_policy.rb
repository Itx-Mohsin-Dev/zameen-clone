class FavoritePolicy < ApplicationPolicy
  def index?
    user.buyer? || user.admin?
  end

  def destroy?
    user == record.user || user.admin?
  end
end