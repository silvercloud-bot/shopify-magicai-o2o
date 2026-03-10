# frozen_string_literal: true

class PosOrdersController < AuthenticatedController
  # POST /api/pos_orders
  def create
    # 1. บันทึก Order ลงระบบ Shopify (ผ่าน API ปกติ)
    # สมมติว่า order ถูกสร้างเรียบร้อยแล้ว
    order_id = params[:shopify_order_id]
    location_id = params[:location_id]
    payment_method = params[:payment_method]

    # 2. เรียกใช้งาน Hardware ผ่าน Service
    hardware_service = PosHardwareService.new(current_shop)

    # ถ้าจ่ายเงินสด ให้เปิดลิ้นชัก
    if payment_method == 'cash'
      hardware_service.open_cash_drawer(
        location_id, 
        staff_name: params[:staff_name], 
        order_id: order_id
      )
    end

    # สั่งพิมพ์ใบเสร็จอัตโนมัติ
    hardware_service.print_receipt({ name: order_id }, location_id)

    render json: { status: 'success', message: 'Order processed and hardware triggered' }
  rescue => e
    render json: { status: 'error', message: e.message }, status: :unprocessable_entity
  end

  # POST /api/pos_orders/daily_summary
  def daily_summary
    DailyReportingService.new(current_shop).send_daily_summary
    render json: { status: 'success' }
  end
end
