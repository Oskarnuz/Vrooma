class CreateCartItems < ActiveRecord::Migration[7.2]
  def change
    create_table :cart_items do |t|
      t.string     :session_id,   null: false
      t.references :product,      null: false, foreign_key: true
      t.integer    :quantity,     null: false, default: 1
      t.string     :variant_name  # optional variant info

      t.timestamps
    end

    add_index :cart_items, :session_id
    add_index :cart_items, [:session_id, :product_id, :variant_name],
              unique: true, name: 'index_cart_items_uniqueness'
  end
end
