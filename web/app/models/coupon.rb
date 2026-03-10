class Coupon < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :discount_value, numericality: { greater_than: 0 }

  scope :active, -> { where(is_active: true) }

  def valid_coupon?
    return false unless is_active
    return false if expires_at && expires_at < Time.current
    return false if max_uses && uses_count >= max_uses
    true
  end

  def apply_discount(amount)
    case discount_type
    when 'percentage'
      amount * (1 - discount_value / 100)
    when 'fixed'
      [amount - discount_value, 0].max
    else
      amount
    end
  end
end
