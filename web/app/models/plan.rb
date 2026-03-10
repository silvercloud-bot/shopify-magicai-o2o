class Plan < ApplicationRecord
  has_many :orders
  has_many :commercial_projects, through: :orders

  validates :name, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :credits, numericality: { greater_than: 0 }

  scope :active, -> { where(is_active: true) }

  PLAN_TYPES = %w[prepaid monthly yearly].freeze

  def features_list
    JSON.parse(features || '{}')
  rescue
    {}
  end
end
