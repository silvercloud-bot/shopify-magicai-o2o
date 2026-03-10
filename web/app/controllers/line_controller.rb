class LineController < ApplicationController
  include ShopifyApp::EnsureInstalled

  def send
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end

    user_id = params[:user_id].to_s
    message = params[:message].to_s

    if user_id.empty? || message.empty?
      render(json: { error: "user_id and message required" }, status: :bad_request) and return
    end

    resp = LineMessagingService.new(token).push(user_id, message)
    render(json: { code: resp.code, body: resp.parsed_response })
  end

  def flex
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end
    user_id = params[:user_id].to_s
    contents = params[:contents]
    if user_id.empty? || contents.nil?
      render(json: { error: "user_id and contents required" }, status: :bad_request) and return
    end
    resp = HTTParty.post(
      "https://api.line.me/v2/bot/message/push",
      headers: { "Content-Type" => "application/json", "Authorization" => "Bearer #{token}" },
      body: { to: user_id, messages: [{ type: "flex", altText: "Notification", contents: contents }] }.to_json
    )
    render(json: { code: resp.code, body: resp.parsed_response })
  end

  def rich_menu_create
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end
    rm = params[:rich_menu]
    if rm.nil?
      render(json: { error: "rich_menu json required" }, status: :bad_request) and return
    end
    resp = HTTParty.post(
      "https://api.line.me/v2/bot/richmenu",
      headers: { "Content-Type" => "application/json", "Authorization" => "Bearer #{token}" },
      body: rm.to_json
    )
    render(json: { code: resp.code, body: resp.parsed_response })
  end

  def rich_menu_switch_by_tag
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end
    rich_menu_id = params[:rich_menu_id].to_s
    tag = params[:tag].to_s
    if rich_menu_id.empty? || tag.empty?
      render(json: { error: "rich_menu_id and tag required" }, status: :bad_request) and return
    end
    shop_domain = ShopifyAPI::Context.active_session&.shop || ""
    ids = fetch_customer_ids_by_tag(tag)
    links = LineLink.where(shopify_domain: shop_domain, customer_id: ids)
    count = 0
    links.find_each do |link|
      HTTParty.post(
        "https://api.line.me/v2/bot/user/#{link.line_user_id}/richmenu/#{rich_menu_id}",
        headers: { "Authorization" => "Bearer #{token}" }
      )
      count += 1
    end
    render(json: { ok: true, switched: count })
  end

  def rich_menu_switch_all
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end
    rich_menu_id = params[:rich_menu_id].to_s
    if rich_menu_id.empty?
      render(json: { error: "rich_menu_id required" }, status: :bad_request) and return
    end
    shop_domain = ShopifyAPI::Context.active_session&.shop || ""
    links = LineLink.where(shopify_domain: shop_domain)
    count = 0
    links.find_each do |link|
      HTTParty.post(
        "https://api.line.me/v2/bot/user/#{link.line_user_id}/richmenu/#{rich_menu_id}",
        headers: { "Authorization" => "Bearer #{token}" }
      )
      count += 1
    end
    render(json: { ok: true, switched: count })
  end

  def rich_menu_upload_image
    token = ENV["LINE_CHANNEL_ACCESS_TOKEN"]
    unless token.present?
      render(json: { error: "LINE_CHANNEL_ACCESS_TOKEN missing" }, status: :unprocessable_entity) and return
    end
    rich_menu_id = params[:id].to_s.presence || params[:rich_menu_id].to_s
    image_base64 = params[:image_base64].to_s
    content_type = params[:content_type].presence || "image/jpeg"
    if rich_menu_id.empty? || image_base64.empty?
      render(json: { error: "id and image_base64 required" }, status: :bad_request) and return
    end
    data = Base64.decode64(image_base64.split(",").last)
    resp = HTTParty.post(
      "https://api.line.me/v2/bot/richmenu/#{rich_menu_id}/content",
      headers: { "Authorization" => "Bearer #{token}", "Content-Type" => content_type },
      body: data
    )
    render(json: { code: resp.code, body: resp.parsed_response })
  end

  private

  def fetch_customer_ids_by_tag(tag)
    query = <<~GRAPHQL
      query($query: String!, $cursor: String) {
        customers(first: 100, query: $query, after: $cursor) {
          edges { cursor node { id } }
          pageInfo { hasNextPage }
        }
      }
    GRAPHQL
    ids = []
    cursor = nil
    loop do
      client = ShopifyAPI::Clients::Graphql::Admin.new(session: ShopifyAPI::Context.active_session)
      resp = client.query(query:, variables: { query: "tag:'#{tag}'", cursor: cursor })
      edges = resp.body.dig("data", "customers", "edges") || []
      edges.each do |edge|
        gid = edge.dig("node", "id")
        ids << gid.split("/").last if gid
      end
      break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
      cursor = edges.last["cursor"]
    end
    ids
  end
end
