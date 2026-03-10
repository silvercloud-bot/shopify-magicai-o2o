class LineNotificationJob < ApplicationJob
  queue_as :default

  def perform(order_id)
    order = Order.find(order_id)
    project = order.commercial_project
    return unless project

    # Try to find a LINE link for this client email (mocking connection for now)
    # in a real app, we'd likely have linked the account
    line_link = LineLink.find_by(customer_id: project.id.to_s) # Using project.id as a mock customer_id link
    return unless line_link

    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    return unless token.present?

    message = "🎉 Payment Successful!\n\nPlan: #{order.plan.name}\nAmount: ฿#{order.amount}\nCredits Added: #{order.plan.credits}\n\nThank you for choosing MagicAI!"

    HTTParty.post(
      "https://api.line.me/v2/bot/message/push",
      headers: { "Content-Type" => "application/json", "Authorization" => "Bearer #{token}" },
      body: { to: line_link.line_user_id, messages: [{ type: "text", text: message }] }.to_json
    )
  end
end
