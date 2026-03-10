# frozen_string_literal: true

require 'httparty'

class PosHardwareService
  class GenesisClient
    BASE_URL = "https://genesis-api.shopifycloud.com" # Placeholder for actual Genesis API

    def create_remote_action_log(sku, message)
      # ในแอปจริง คุณจะใช้ Token หรือ API Key ในการเรียก Genesis API
      # สำหรับ Demo เราจะจำลองการเรียกผ่าน HTTParty
      Rails.logger.info "[GENESIS_API] Sending to #{sku}: #{message}"
      # HTTParty.post("#{BASE_URL}/devices/#{sku}/logs", body: { message: message })
      { 'log' => { 'status' => 'success' } }
    end
  end

  def initialize(shop)
    @shop = shop
    @client = GenesisClient.new
  end

  # สั่งพิมพ์ใบเสร็จโดยหาเครื่องพิมพ์ที่ผูกกับ location นั้นๆ
  def print_receipt(order_data, location_id)
    printer = @shop.hardware_devices.find_by(
      device_type: :printer, 
      shopify_location_id: location_id
    )

    return unless printer

    @client.create_remote_action_log(
      printer.genesis_sku, 
      "Printing receipt for Order: #{order_data[:name]}"
    )
  end

  # สั่งเปิดลิ้นชักเก็บเงิน
  def open_cash_drawer(location_id, staff_name: "System", order_id: nil)
    drawer = @shop.hardware_devices.find_by(
      device_type: :cash_drawer, 
      shopify_location_id: location_id
    )

    return unless drawer

    # 1. สั่งงานจริงผ่าน Genesis Client
    @client.create_remote_action_log(
      drawer.genesis_sku, 
      "Opening cash drawer - Staff: #{staff_name} - Order: #{order_id || 'No Sale'}"
    )

    # 2. บันทึก Event ลง Database ของเรา
    event = @shop.hardware_events.create!(
      hardware_device: drawer,
      event_type: order_id ? 'drawer_open' : 'no_sale',
      staff_name: staff_name,
      metadata: { order_id: order_id, location_id: location_id }
    )

    # 3. วิเคราะห์ความปกติ/ผิดปกติทันที
    DrawerSecurityService.new(@shop).analyze_event(event)

    # 4. ส่ง Log ไปที่ Cloudflare D1 (Edge) เพื่อความเร็วสูงสุดและสำรองข้อมูล
    EdgeBridgeService.new(@shop).log_hardware_event(
      event.event_type,
      { staff: staff_name, order_id: order_id, location_id: location_id }
    )
  end
end
