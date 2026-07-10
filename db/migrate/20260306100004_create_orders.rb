class CreateOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :orders do |t|
      t.references :user, null: true, foreign_key: true  # nil for guests

      # Order identification
      t.string  :number,       null: false   # e.g. VRM-20260306-0001
      t.string  :secure_token, null: false   # for guest order tracking URL

      # Status
      t.integer :status,       null: false, default: 0
      # 0:pending 1:paid 2:processing 3:shipped 4:delivered 5:cancelled

      # Amounts (COP pesos)
      t.integer :subtotal,     null: false, default: 0
      t.integer :shipping_cost, null: false, default: 0
      t.integer :total,        null: false, default: 0

      # Guest info (nullable for registered users)
      t.string  :guest_email
      t.string  :guest_name
      t.string  :guest_phone

      # Shipping address
      t.string  :shipping_first_name
      t.string  :shipping_last_name
      t.string  :shipping_phone
      t.string  :shipping_address
      t.string  :shipping_city
      t.string  :shipping_state
      t.string  :shipping_country,  default: 'Colombia'
      t.string  :shipping_zip

      # Stripe
      t.string  :stripe_checkout_session_id
      t.string  :stripe_payment_intent_id

      # Tracking
      t.string  :tracking_number
      t.string  :tracking_url

      t.text    :notes
      t.datetime :paid_at
      t.datetime :shipped_at
      t.datetime :delivered_at

      t.timestamps
    end

    add_index :orders, :number,       unique: true
    add_index :orders, :secure_token, unique: true
    add_index :orders, :status
    add_index :orders, :guest_email
    add_index :orders, :stripe_checkout_session_id
  end
end
