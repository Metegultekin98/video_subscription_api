class CreatePlans < ActiveRecord::Migration[8.1]
  def change
    create_table :plans do |t|
      t.string :product_id, null: false
      t.string :name, null: false
      t.integer :interval_days, null: false
      t.timestamps
    end
    add_index :plans, :product_id, unique: true
  end
end
