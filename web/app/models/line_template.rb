class LineTemplate < ApplicationRecord
  validates :shopify_domain, presence: true
  validates :name, presence: true
  validates :kind, presence: true
end
