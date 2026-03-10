require_relative 'web/config/environment'

puts "🚀 Starting Global Edge Stack Test (o2o Design Signature POS)"
puts "------------------------------------------------------------"

shop = Shop.last
unless shop
  puts "❌ Error: No shop found in database. Run 'npm run dev' and install the app first."
  exit 1
end

service = EdgeBridgeService.new(shop)

# 1. Test D1 Logging (Secured)
puts "📡 Testing D1 Secure Logging..."
log_res = service.log_hardware_event("CLI_SYSTEM_TEST", { status: "running", engine: "antigravity" })
if log_res.success?
  puts "✅ D1 Success: #{log_res.body}"
else
  puts "❌ D1 Failed: #{log_res.code} - #{log_res.body}"
end

# 2. Test R2 Image Upload (Secured)
puts "\n📦 Testing R2 Image Upload..."
dummy_image = "Fake Image Data - Antigravity Test"
r2_res = service.upload_cctv_image("test_cli_#{Time.now.to_i}", dummy_image)
if r2_res.success?
  puts "✅ R2 Success: #{r2_res.body}"
else
  puts "❌ R2 Failed: #{r2_res.code} - #{r2_res.body}"
end

# 3. Test KV Config Retrieval (Secured)
puts "\n⚙️ Testing KV Config Retrieval..."
kv_res = service.get_edge_config
if kv_res.any?
  puts "✅ KV Success: #{kv_res.inspect}"
else
  puts "❌ KV Failed: Received empty or invalid config."
end

puts "\n------------------------------------------------------------"
puts "🏁 Test Suite Finished."
