class SegmentCountsSchedulerJob < ApplicationJob
  queue_as :default

  def perform
    Shop.find_each do |shop|
      shop.with_shopify_session do
        query = <<~GRAPHQL
          query($cursor: String) {
            segments(first: 100, after: $cursor) {
              edges { cursor node { id name query } }
              pageInfo { hasNextPage }
            }
          }
        GRAPHQL
        cursor = nil
        loop do
          client = ShopifyAPI::Clients::Graphql::Admin.new(session: ShopifyAPI::Context.active_session)
          resp = client.query(query:, variables: { cursor: cursor })
          edges = resp.body.dig("data", "segments", "edges") || []
          edges.each do |e|
            n = e["node"]
            SegmentCountJob.perform_later(
              shop_domain: shop.shopify_domain,
              segment_id: n["id"],
              segment_name: n["name"],
              query: n["query"]
            )
          end
          break unless resp.body.dig("data", "segments", "pageInfo", "hasNextPage")
          cursor = edges.last["cursor"]
        end
      end
    end
    hour = ENV.fetch("SEGMENT_COUNTS_CRON_HOUR", "2").to_i
    minute = ENV.fetch("SEGMENT_COUNTS_CRON_MINUTE", "0").to_i
    now = Time.zone.now
    target_today = now.change(hour:, min: minute)
    next_run = target_today > now ? target_today : target_today + 1.day
    SegmentCountsSchedulerJob.set(wait_until: next_run).perform_later
  end
end
