class LineCampaignJob < ApplicationJob
  queue_as :default

  def perform(campaign_id)
    lc = LineCampaign.find(campaign_id)
    shop = lc.shopify_domain
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    return unless token.present?
    ids = JSON.parse(lc.recipients_json || "[]")
    service = LineMessagingService.new(token)
    LineLink.where(shopify_domain: shop, customer_id: ids).find_each do |link|
      if lc.template_kind == "flex" && lc.flex_json.present?
        HTTParty.post(
          "https://api.line.me/v2/bot/message/push",
          headers: { "Content-Type" => "application/json", "Authorization" => "Bearer #{token}" },
          body: { to: link.line_user_id, messages: [{ type: "flex", altText: "Campaign", contents: JSON.parse(lc.flex_json) }] }.to_json
        )
      else
        service.push(link.line_user_id, lc.message_text.to_s)
      end
    end
    lc.update!(status: "sent")
  end

  private
end
