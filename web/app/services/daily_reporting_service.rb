# frozen_string_literal: true

require 'httparty'

class DailyReportingService
  LINE_NOTIFY_API = "https://notify-api.line.me/api/notify"
  LINE_NOTIFY_TOKEN = ENV['LINE_NOTIFY_TOKEN'] || "YOUR_LINE_NOTIFY_TOKEN_HERE"

  def initialize(shop)
    @shop = shop
  end

  def send_daily_summary(date = Date.today)
    # 1. รวบรวมข้อมูลยอดขาย (จำลองข้อมูลจาก Database)
    # ในแอปจริงคุณจะคิวรี่จากตาราง Orders
    total_sales = 12500.50 
    order_count = 45
    avg_ticket = total_sales / order_count
    
    # 2. ข้อมูลความปลอดภัย (จาก HardwareEvent ที่เราทำไว้)
    incidents = @shop.hardware_events
                     .where(created_at: date.all_day)
                     .where(severity: ['warning', 'critical'])
                     .count

    # 3. สร้างข้อความสรุป
    message = <<~MSG
      📊 [Daily Summary] - #{date.strftime('%d %b %Y')}
      🏪 Shop: #{@shop.shopify_domain}
      
      💰 Total Sales: ฿#{total_sales.to_f.round(2)}
      🛒 Orders: #{order_count}
      平均 Ticket: ฿#{avg_ticket.round(2)}
      
      🚨 Security Events: #{incidents}
      
      ✅ All systems operational.
    MSG

    send_line_notification(message)
  end

  private

  def send_line_notification(message)
    return if LINE_NOTIFY_TOKEN == "YOUR_LINE_NOTIFY_TOKEN_HERE"

    HTTParty.post(
      LINE_NOTIFY_API,
      headers: {
        "Content-Type" => "application/x-www-form-urlencoded",
        "Authorization" => "Bearer #{LINE_NOTIFY_TOKEN}"
      },
      body: { message: message }
    )
  rescue StandardError => e
    Rails.logger.error "[DAILY_REPORT_ERROR] #{e.message}"
  end
end
