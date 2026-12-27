class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.decimal :subtotal, precision: 10, scale: 2, null: false
      t.decimal :delivery_fee, precision: 10, scale: 2, null: false, default: 0
      t.decimal :total, precision: 10, scale: 2, null: false
      t.string :currency, null: false, default: "ZAR"
      t.string :stripe_payment_intent_id
      t.datetime :placed_at

      t.timestamps
    end

    add_index :orders, :stripe_payment_intent_id, unique: true

    add_check_constraint :orders, "subtotal >= 0", name: "orders_subtotal_non_negative"

    add_check_constraint :orders, "delivery_fee >= 0", name: "orders_delivery_fee_non_negative"

    add_check_constraint :orders, "total >= 0", name: "orders_total_non_negative"

    add_check_constraint :orders, "status IN ('pending', 'paid', 'cancelled')", name: "orders_valid_status"

    add_check_constraint :orders, "currency = 'ZAR'", name: "order_currency_zar"
  end
end
