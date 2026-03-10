require "httparty"

class LineMessagingService
  def initialize(token = ENV["LINE_CHANNEL_ACCESS_TOKEN"], shopify_domain: nil)
    @token = token
    @shopify_domain = shopify_domain
  end

  def push(user_id, text)
    resp = HTTParty.post(
      "https://api.line.me/v2/bot/message/push",
      headers: {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{@token}"
      },
      body: {
        to: user_id,
        messages: [{ type: "text", text: text }]
      }.to_json
    )
    LineMessageLog.create!(
      shopify_domain: @shopify_domain,
      line_user_id: user_id,
      message_type: "text",
      payload_json: { text: text }.to_json,
      status_code: resp.code
    )
    resp
  end
end
