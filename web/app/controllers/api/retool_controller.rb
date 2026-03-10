# frozen_string_literal: true

module Api
  class RetoolController < ApplicationController
    include ShopifyApp::EnsureAuthenticatedLinks # Ensure Shopify session or App Bridge Auth if needed
    # Skip for demo or use API Key auth for real Retool connection
    skip_around_action :activate_shopify_session, only: [:metrics, :inventory, :staff_performance, :test_edge], raise: false
    skip_before_action :verify_authenticity_token

    def metrics
      # สรุปภาพรวมกำไรและการประหยัดต้นทุนสำหรับ Retool Dashboard
      render json: {
        total_revenue_thb: 154200.75,
        loss_prevented_thb: 45200.00,
        hours_saved: 168.5,
        target_met_percentage: 94.2,
        chart_data: [
          { date: '2026-01-25', sales: 12000 },
          { date: '2026-01-26', sales: 15000 },
          { date: '2026-01-27', sales: 18000 },
          { date: '2026-01-28', sales: 14000 }
        ]
      }
    end

    def inventory
      # ข้อมูลสต็อกละเอียดสำหรับ Retool Inventory Management
      # ในแอปจริงจะดึงจาก @shop.products หรือคลังสินค้าภายนอก
      render json: [
        { id: 1, name: 'Premium T-Shirt', sku: 'TS-001', stock: 15, reorder_point: 10, status: 'Normal' },
        { id: 2, name: 'Denim Jacket', sku: 'DJ-502', stock: 2, reorder_point: 5, status: 'Low Stock' },
        { id: 3, name: 'Canvas Sneakers', sku: 'SN-99', stock: 24, reorder_point: 8, status: 'Normal' }
      ]
    end

    def adjust_stock
      # Action สำหรับ Retool เมื่อกดปุ่ม 'Update Stock'
      # params[:sku], params[:adjustment]
      render json: { 
        status: 'success', 
        message: "Stock for #{params[:sku]} adjusted by #{params[:adjustment]} units",
        updated_at: Time.current
      }
    end

    def staff_performance
      # ข้อมูล HR/Commissions สำหรับ Retool HR Tool
      render json: [
        { staff_name: 'Khun Anna', hours: 42, commission_thb: 12500, quality_score: 4.9 },
        { staff_name: 'Khun Bella', hours: 38, commission_thb: 10200, quality_score: 4.7 }
      ]
    end

    def test_edge
      shop = Shop.last # Get the most recently installed shop
      if shop.nil?
        render json: { status: "error", message: "No Shop found in database. Please install app first." }, status: :unprocessable_entity
        return
      end

      # เรียกใช้ EdgeBridgeService เพื่อส่งข้อมูลไป Cloudflare จริงๆ
      response = EdgeBridgeService.new(shop).log_hardware_event(
        "UI Manual Sync Test",
        { staff: "Admin Command Center", source: "Browser UI", system: "Secured HMAC" }
      )

      if response.success?
        render json: { 
          status: "success", 
          message: "Event logged to Cloudflare D1 successfully!",
          edge_response: response.parsed_response
        }
      else
        render json: { 
          status: "error", 
          message: "Cloudflare Edge denied request: #{response.code}",
          detail: response.body
        }, status: :bad_gateway
      end
    end

    def sync_inventory
      shop = Shop.last
      products = [
        { id: "1", title: "Premium T-Shirt (Edge)", price: 25.00, image: "https://burst.shopifycdn.com/photos/black-t-shirt.jpg?width=446" },
        { id: "2", title: "Denim Jacket (Edge)", price: 85.00, image: "https://burst.shopifycdn.com/photos/blue-denim-jacket.jpg?width=446" },
        { id: "3", title: "Canvas Sneakers (Edge)", price: 45.00, image: "https://burst.shopifycdn.com/photos/white-sneakers.jpg?width=446" },
        { id: "4", title: "Leather Wallet (Edge)", price: 30.00, image: "https://burst.shopifycdn.com/photos/leather-wallet.jpg?width=446" },
      ]

      response = EdgeBridgeService.new(shop).sync_inventory_to_edge(products)
      
      if response.success?
        render json: { status: "success", message: "Inventory pushed to Global Edge" }
      else
        render json: { status: "error", message: "Sync failed" }, status: :bad_gateway
      end
    end
  end
end
