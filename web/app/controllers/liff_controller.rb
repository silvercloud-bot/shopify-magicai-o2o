class LiffController < ApplicationController
  protect_from_forgery except: [:profile, :submit]

  def profile
    render(template: "liff/profile", layout: false)
  end

  def submit
    uid = params[:line_user_id].to_s
    shop_domain = params[:shopify_domain].to_s
    customer_id = params[:customer_id].to_s
    email = params[:email].to_s
    phone = params[:phone].to_s
    prefs = params[:preferences_json]
    link = LineLink.find_or_initialize_by(shopify_domain: shop_domain, customer_id: customer_id, line_user_id: uid)
    link.email = email
    link.phone = phone
    link.preferences_json = prefs
    link.save!
    render(json: { ok: true })
  rescue => e
    render(json: { ok: false, error: e.message }, status: :unprocessable_entity)
  end
end
