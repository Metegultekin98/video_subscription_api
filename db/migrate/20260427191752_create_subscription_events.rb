class CreateSubscriptionEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :subscription_events do |t|
      t.references :subscription, null: false, foreign_key: true
      t.string :notification_uuid, null: false
      t.string :event_type, null: false
      t.decimal :amount, precision: 10, scale: 2
      t.string :currency, limit: 3
      t.datetime :purchase_date
      t.datetime :expires_date
      t.timestamps
    end
    add_index :subscription_events, :notification_uuid, unique: true
    add_index :subscription_events, :event_type
  end
end
