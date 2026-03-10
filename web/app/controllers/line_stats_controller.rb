class LineStatsController < AuthenticatedController
  def index
    shop = current_shopify_session.shop
    start_date = Time.zone.parse(params[:start]) rescue Time.zone.now.beginning_of_month
    end_date = Time.zone.parse(params[:end]) rescue Time.zone.now.end_of_month
    linkage = LineLink.where(shopify_domain: shop).count
    messages = LineMessageLog.where(shopify_domain: shop, created_at: start_date..end_date).count
    render(json: {
      linkage_users: linkage,
      messages_delivered: messages,
      period: { start: start_date, end: end_date },
      plan: { name: "Free Plan", messages_quota: 300, linkage_quota: 100 }
    })
  end
end
