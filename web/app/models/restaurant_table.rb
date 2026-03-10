# frozen_string_literal: true

class RestaurantTable < ApplicationRecord
  belongs_to :shop

  enum status: {
    available: 'available',
    occupied: 'occupied',
    reserved: 'reserved',
    cleaning: 'cleaning'
  }

  validates :name, presence: true
  
  scope :by_status, ->(status) { where(status: status) }
end
