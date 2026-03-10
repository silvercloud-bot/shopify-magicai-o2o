class LineRule < ApplicationRecord
  validates :shopify_domain, presence: true
  validates :event_type, presence: true
end
