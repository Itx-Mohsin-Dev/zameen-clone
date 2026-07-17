class PropertyReport < ApplicationRecord
  belongs_to :property
  belongs_to :reporter, class_name: "User"

  validates :reason, presence: true
end