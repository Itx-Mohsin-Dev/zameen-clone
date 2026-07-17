class PropertyPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    user.seller? || user.admin?
  end

  def update?
    user == record.user || user.admin?
  end

  def destroy?
    user == record.user || user.admin?
  end

  def favorite?
    user.buyer? || user.admin?
  end

  def inquiry?
    user.buyer? || user.admin?
  end

  def my_listings?
    user.seller? || user.admin?
  end

  class Scope < Scope
    def resolve
      if user && user.admin?
        scope.all
      elsif user && user.seller?
        scope.where(user: user)
      else
        scope.approved
      end
    end
  end
end