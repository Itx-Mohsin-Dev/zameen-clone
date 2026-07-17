class Inquiry < ApplicationRecord
  belongs_to :user
  belongs_to :property

  enum :status, pending: 0, replied: 1, resolved: 2

  validates :message, presence: true
end