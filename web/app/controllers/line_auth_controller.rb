class LineAuthController < ApplicationController
  include ShopifyApp::EnsureInstalled
  protect_from_forgery except: :callback

  def login
    customer_id = params[:customer_id].to_s
    if customer_id.empty?
      render(json: { error: "customer_id required" }, status: :bad_request) and return
    end
    state = SecureRandom.hex(16)
    session[:line_link_state] = { state:, customer_id: }
    redirect_uri = callback_url
    url = LineOauthService.new.authorize_url(redirect_uri:, state:)
    redirect_to(url, allow_other_host: true)
  end

  def callback
    s = session.delete(:line_link_state)
    if s.nil? || s[:state] != params[:state]
      render(json: { error: "invalid state" }, status: :unprocessable_entity) and return
    end
    code = params[:code]
    oauth = LineOauthService.new
    token_resp = oauth.exchange_code(code:, redirect_uri: callback_url)
    access_token = token_resp["access_token"]
    profile = oauth.profile(access_token:)
    shop_domain = ShopifyAPI::Context.active_session&.shop || ""
    link = LineLink.find_or_initialize_by(
      shopify_domain: shop_domain,
      customer_id: s[:customer_id],
      line_user_id: profile["userId"]
    )
    link.line_display_name = profile["displayName"]
    link.save!
    render(json: { ok: true, link: link.as_json })
  rescue => e
    render(json: { ok: false, error: e.message }, status: :internal_server_error)
  end

  private

  def callback_url
    uri = URI.parse(request.url)
    uri.path = "/api/line/callback"
    uri.query = nil
    uri.to_s
  end
end
