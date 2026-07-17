class Property < ApplicationRecord
  belongs_to :user
  has_many_attached :images
  has_many :favorites, dependent: :destroy
  has_many :inquiries, dependent: :destroy

  enum :property_type, house: 0, apartment: 1, plot: 2, commercial: 3
  enum :status, pending: 0, approved: 1, rejected: 2, sold: 3, rented: 4
  enum :purpose, sale: 0, rent: 1

  validates :title, :description, :location, :city, :price, :property_type, presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :bedrooms, :bathrooms, numericality: { greater_than_or_equal_to: 0, allow_nil: true }

def image_urls
  return [] unless images.attached?
  
  images.map do |image|
    begin
      # ✅ Use this for Cloudinary URLs
      image.url
    rescue => e
      nil
    end
  end.compact
end

  def self.ransackable_attributes(auth_object = nil)
    %w[title city property_type price bedrooms bathrooms area status purpose]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end
end