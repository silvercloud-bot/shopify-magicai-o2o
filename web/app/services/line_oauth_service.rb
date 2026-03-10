require "httparty"
require "uri"

class LineOauthService
  AUTH_URL = "https://access.line.me/oauth2/v2.1/authorize"
  TOKEN_URL = "https://api.line.me/oauth2/v2.1/token"
  PROFILE_URL = "https://api.line.me/v2/profile"

  def initialize(channel_id: ENV["LINE_CHANNEL_ID"], channel_secret: ENV["LINE_CHANNEL_SECRET"])
    @channel_id = channel_id
    @channel_secret = channel_secret
  end

  def authorize_url(redirect_uri:, state:, scope: "profile openid")
    params = {
      response_type: "code",
      client_id: @channel_id,
      redirect_uri: redirect_uri,
      state: state,
      scope: scope
    }
    "#{AUTH_URL}?#{URI.encode_www_form(params)}"
  end

  def exchange_code(code:, redirect_uri:)
    resp = HTTParty.post(
      TOKEN_URL,
      headers: { "Content-Type" => "application/x-www-form-urlencoded" },
      body: {
        grant_type: "authorization_code",
        code: code,
        redirect_uri: redirect_uri,
        client_id: @channel_id,
        client_secret: @channel_secret
      }
    )
    resp.parsed_response
  end

  def profile(access_token:)
    HTTParty.get(
      PROFILE_URL,
      headers: { "Authorization" => "Bearer #{access_token}" }
    ).parsed_response
  end
end
