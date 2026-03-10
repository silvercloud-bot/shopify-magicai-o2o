class AddRecipientsToLineCampaigns < ActiveRecord::Migration[7.1]
  def change
    add_column :line_campaigns, :recipients_json, :text
  end
end
