class LineCampaign < ApplicationRecord
  validates :shopify_domain, presence: true
  validates :name, presence: true
  enum status: { draft: "draft", scheduled: "scheduled", sent: "sent", canceled: "canceled" }
end
