line_creds = Rails.application.credentials.dig(:line) rescue nil
if line_creds
  ENV["LINE_CHANNEL_ID"] ||= line_creds[:channel_id]
  ENV["LINE_CHANNEL_SECRET"] ||= line_creds[:channel_secret]
  ENV["LINE_CHANNEL_ACCESS_TOKEN"] ||= line_creds[:channel_access_token]
end

local_path = Rails.root.join("config", "line.local.yml")
if File.exist?(local_path)
  begin
    local = YAML.load_file(local_path).transform_keys(&:to_s)
    ENV["LINE_CHANNEL_ID"] ||= local["channel_id"]
    ENV["LINE_CHANNEL_SECRET"] ||= local["channel_secret"]
    ENV["LINE_CHANNEL_ACCESS_TOKEN"] ||= local["channel_access_token"]
    ENV["LINE_LIFF_ID"] ||= local["liff_id"]
  rescue StandardError => e
    Rails.logger.warn "[LINE] Failed to load config/line.local.yml: #{e.message}"
  end
end
