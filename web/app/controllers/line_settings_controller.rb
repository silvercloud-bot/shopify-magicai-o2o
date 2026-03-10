class LineSettingsController < AuthenticatedController
  def status
    render(json: {
      channel_id_present: ENV["LINE_CHANNEL_ID"].present?,
      channel_secret_present: ENV["LINE_CHANNEL_SECRET"].present?,
      access_token_present: ENV["LINE_CHANNEL_ACCESS_TOKEN"].present?,
      liff_id_present: ENV["LINE_LIFF_ID"].present?
    })
  end
end
