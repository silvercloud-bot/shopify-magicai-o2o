# frozen_string_literal: true

require 'openssl'
require 'httparty'

# EdgeBridgeService manages communication with Cloudflare Edge Stack (D1, R2, KV).
# It implements HMAC-SHA256 signing for all requests to ensure zero-trust security.
class EdgeBridgeService < ApplicationService
  EDGE_WORKER_URL = ENV['EDGE_WORKER_URL'] || 'https://o2o-pos-edge-bridge.aekbuffalo.workers.dev'

  # @param [Shop] shop The Shopify store context
  def initialize(shop)
    @shop = shop
    # Secret key should be stored in ENV or Rails credentials in production
    @secret_key = ENV['EDGE_SECRET_KEY'] || 'o2o_design_ultra_secret_2026'
  end

  # Store CCTV images or hardware evidence in Cloudflare R2
  def upload_cctv_image(event_id, image_data)
    execute_edge_request(:put, "/images/cctv_#{event_id}.jpg", body: image_data, content_type: 'image/jpeg')
  end

  # High-speed hardware event logging to Cloudflare D1
  def log_hardware_event(event_type, metadata = {})
    payload = { shop: @shop.shopify_domain, event: event_type, metadata: metadata }.to_json
    execute_edge_request(:post, "/log-event", body: payload)
  end

  # Retrieve real-time configuration or feature flags from Cloudflare KV
  # Implements the Stale-While-Revalidate pattern (Fast retrieval from Edge)
  def get_edge_config
    response = execute_edge_request(:get, "/config?shop=#{@shop.shopify_domain}")
    
    if response.success?
      JSON.parse(response.body)
    else
      Rails.logger.error "[EdgeBridge] Failed to fetch config: #{response.code}"
      {}
    end
  rescue JSON::ParserError => e
    Rails.logger.error "[EdgeBridge] JSON Parse Error: #{e.message}"
    {}
  end

  # Push inventory data to Edge KV for instant global access (SWR Pattern)
  def sync_inventory_to_edge(products_data)
    payload = { 
      last_update: Time.now.to_i,
      items: products_data 
    }.to_json
    
    # We use the same authenticated channel to push inventory
    execute_edge_request(:post, "/sync-inventory", body: payload)
  end

  private

  # General wrapper for authenticated Edge requests
  def execute_edge_request(method, path_with_query, body: nil, content_type: 'application/json')
    timestamp = Time.now.to_i
    signature = generate_signature(path_with_query, timestamp)

    headers = {
      'X-O2O-Signature' => signature,
      'X-O2O-Timestamp' => timestamp.to_s,
      'Content-Type' => content_type
    }

    url = "#{EDGE_WORKER_URL}#{path_with_query}"
    
    case method
    when :get  then HTTParty.get(url, headers: headers)
    when :post then HTTParty.post(url, body: body, headers: headers)
    when :put  then HTTParty.put(url, body: body, headers: headers)
    end
  rescue StandardError => e
    Rails.logger.error "[EdgeBridge] Critical Request Error: #{e.message}"
    Struct.new(:success?, :body, :code).new(false, e.message, 500)
  end

  def generate_signature(payload, timestamp)
    OpenSSL::HMAC.hexdigest('SHA256', @secret_key, "#{payload}#{timestamp}")
  end
end
