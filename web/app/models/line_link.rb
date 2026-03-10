class LineLink < ApplicationRecord
  validates :shopify_domain, presence: true
  validates :customer_id, presence: true
  validates :line_user_id, presence: true
  validates :line_user_id, uniqueness: { scope: [:shopify_domain, :customer_id] }
end
