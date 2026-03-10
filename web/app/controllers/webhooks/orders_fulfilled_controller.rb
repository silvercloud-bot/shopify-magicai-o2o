class Webhooks::OrdersFulfilledController < ApplicationController
  include ShopifyApp::WebhookVerification

  def receive
    order = params
    shop_domain = request.headers["X-Shopify-Shop-Domain"]
    message = "Order fulfilled ##{order[:name] || order[:id]}"
    broadcast_to_linked_customers(shop_domain, message, order.dig(:customer, :id))
    head :ok
  end

  private

  def broadcast_to_linked_customers(shop_domain, message, customer_id = nil)
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    return unless token.present?
    scope = LineLink.where(shopify_domain: shop_domain)
    scope = scope.where(customer_id: customer_id.to_s) if customer_id
    service = LineMessagingService.new(token)
    scope.find_each do |link|
      service.push(link.line_user_id, message)
    end
  end
end
