class CommercialProject < ApplicationRecord
  has_many :generation_assets, foreign_key: :project_id
  has_many :user_usage_credits, foreign_key: :project_id
  has_many :orders, foreign_key: :project_id

  validates :client_name, presence: true
  validates :credits_total, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(status: 'active') }

  def credits_remaining
    (credits_total || 0) - (credits_used || 0)
  end

  def sufficient_credits?(cost)
    credits_remaining >= cost
  end

  def deduct_credits!(cost, model:, prompt:, image_id: nil)
    return false unless sufficient_credits?(cost)

    transaction do
      increment!(:credits_used, cost)
      user_usage_credits.create!(
        model: model,
        engine: 'freepik',
        credits_used: cost,
        prompt: prompt,
        image_id: image_id,
        status: 'completed'
      )
    end
    true
  end
end
