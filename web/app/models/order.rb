class Order < ApplicationRecord
  belongs_to :plan
  belongs_to :commercial_project, foreign_key: :project_id, optional: true

  validates :amount, numericality: { greater_than: 0 }

  scope :completed, -> { where(status: 'completed') }

  STATUSES = %w[pending completed failed refunded].freeze
  GATEWAYS = %w[stripe bank_transfer cash].freeze

  def payload_hash
    JSON.parse(payload || '{}')
  rescue
    {}
  end

  def complete!
    transaction do
      update!(status: 'completed')
      commercial_project.update!(
        credits_total: commercial_project.credits_total + plan.credits
      )
    end
  end
end
