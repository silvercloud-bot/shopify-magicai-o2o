# frozen_string_literal: true

class QueueService
  def initialize(shop)
    @shop = shop
  end

  def create_entry(name, phone)
    last_number = @shop.queue_entries.today.maximum(:queue_number) || 0
    next_number = last_number + 1

    entry = @shop.queue_entries.create!(
      customer_name: name,
      customer_phone: phone,
      queue_number: next_number,
      status: :waiting
    )

    # พิมพ์บัตรคิวผ่าน Genesis (ถ้ามีเครื่องพิมพ์)
    print_queue_ticket(entry)
    
    entry
  end

  def call_queue(entry_id)
    entry = @shop.queue_entries.find(entry_id)
    entry.update(status: :calling)
    
    # ส่งข้อความ LINE แจ้งเตือนลูกค้า (ถ้ามี Token)
    notify_customer(entry)
    
    entry
  end

  private

  def print_queue_ticket(entry)
    # จำลองการส่งคำสั่งพิมพ์ไปยัง PosHardwareService
    hw_service = PosHardwareService.new(@shop)
    # สมมติ location_id เป็นตัวแรกของร้าน
    # hw_service.print_receipt({ name: "Queue ##{entry.queue_number}" }, location_id)
  end

  def notify_customer(entry)
    # ส่ง LINE Notify หรือ SMS
    return unless entry.customer_phone.present?
    
    # Logic สำหรับส่งข้อความ
    msg = "คิวที่ #{entry.queue_number} ของคุณถึงลำดับแล้วครับ กรุณามาที่เคาน์เตอร์"
    Rails.logger.info "[QUEUE_NOTIFY] #{msg} to #{entry.customer_name}"
  end
end
