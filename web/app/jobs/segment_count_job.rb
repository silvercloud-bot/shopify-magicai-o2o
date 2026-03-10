class SegmentCountJob < ApplicationJob
  queue_as :default

  def perform(shop_domain:, segment_id:, segment_name:, query:)
    count = 0
    cursor = nil
    q = <<~GQL
      query($query: String!, $cursor: String) {
        customers(first: 100, query: $query, after: $cursor) {
          edges { cursor node { id } }
          pageInfo { hasNextPage }
        }
      }
    GQL
    shop = Shop.find_by(shopify_domain: shop_domain)
    return unless shop
    shop.with_shopify_session do
      loop do
        client = ShopifyAPI::Clients::Graphql::Admin.new(session: ShopifyAPI::Context.active_session)
        resp = client.query(query: q, variables: { query:, cursor: cursor })
        edges = resp.body.dig("data", "customers", "edges") || []
        count += edges.size
        break unless resp.body.dig("data", "customers", "pageInfo", "hasNextPage")
        cursor = edges.last["cursor"]
      end
    end
    SegmentCount.upsert(
      {
        shopify_domain: shop_domain,
        segment_id: segment_id,
        segment_name: segment_name,
        query: query,
        count: count,
        computed_at: Time.current,
        updated_at: Time.current,
        created_at: Time.current
      },
      unique_by: %i[shopify_domain segment_id]
    )
  end
end
