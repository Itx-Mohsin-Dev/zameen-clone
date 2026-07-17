class InquiryPolicy < ApplicationPolicy
  def index?
    user.buyer? || user.seller? || user.admin?
  end

  def update?
    user.admin? || user == record.user
  end
end