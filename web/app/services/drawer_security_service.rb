# frozen_string_literal: true

require 'httparty'

class DrawerSecurityService
  LINE_NOTIFY_API = "https://notify-api.line.me/api/notify"
  # ในการใช้งานจริง ควรเก็บ token ไว้ใน rails credentials หรือ env variable
  LINE_NOTIFY_TOKEN = ENV['LINE_NOTIFY_TOKEN'] || "YOUR_LINE_NOTIFY_TOKEN_HERE"

  def initialize(shop)
    @shop = shop
  end

  # ตรวจสอบพฤติกรรมผิดปกติ
  def analyze_event(event)
    alerts = []
    image_url = event.image_url || "https://images.pexels.com/photos/6064891/pexels-photo-6064891.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=2" # Mock CCTV image

    # 1. ตรวจสอบการเปิดลิ้นชักนอกเวลาทำการ
    hour = event.created_at.in_time_zone(@shop.iana_timezone || 'UTC').hour
    if hour >= 22 || hour < 6
      msg = "🚨 [URGENT] Drawer opened during OFF-HOURS!\nTime: #{event.created_at}\nStaff: #{event.staff_name}\nShop: #{@shop.shopify_domain}"
      alerts << msg
      event.update(severity: 'critical')
      send_line_notification(msg, image_url)
    end

    # 2. ตรวจสอบพฤติกรรม No Sale ซ้ำๆ
    if event.event_type == 'no_sale'
      recent_no_sales = @shop.hardware_events
                             .where(event_type: 'no_sale', staff_name: event.staff_name)
                             .where('created_at > ?', 1.hour.ago)
                             .count

      if recent_no_sales > 3
        msg = "⚠️ [WARNING] Excessive No-Sale opens!\nStaff #{event.staff_name} opened drawer without sale #{recent_no_sales} times in the last hour.\nShop: #{@shop.shopify_domain}"
        alerts << msg
        event.update(severity: 'warning')
        send_line_notification(msg, image_url)
      end
    end

    alerts
  end

  private

  def send_line_notification(message, image_url = nil)
    return if LINE_NOTIFY_TOKEN == "YOUR_LINE_NOTIFY_TOKEN_HERE"

    body = { message: message }
    if image_url.present?
      body[:imageThumbnail] = image_url
      body[:imageFullsize] = image_url
    end

    HTTParty.post(
      LINE_NOTIFY_API,
      headers: {
        "Content-Type" => "application/x-www-form-urlencoded",
        "Authorization" => "Bearer #{LINE_NOTIFY_TOKEN}"
      },
      body: body
    )
  rescue StandardError => e
    Rails.logger.error "[LINE_NOTIFY_ERROR] #{e.message}"
  end
end
