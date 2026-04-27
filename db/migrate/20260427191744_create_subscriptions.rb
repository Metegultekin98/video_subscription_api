class CreateSubscriptions < ActiveRecord::Migration[8.1]
  def change
    create_table :subscriptions do |t|
      t.string :user_id, null: false
      t.string :transaction_id, null: false
      t.string :product_id, null: false
      t.integer :status, null: false, default: 0
      t.datetime :expires_at
      t.datetime :cancelled_at
      t.timestamps
    end
    add_index :subscriptions, :transaction_id, unique: true
    add_index :subscriptions, :user_id
    add_index :subscriptions, :product_id
    add_index :subscriptions, [ :user_id, :status ]
  end
end
