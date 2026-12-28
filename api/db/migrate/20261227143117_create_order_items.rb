class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: { on_delete: :restrict }
      t.string :book_title, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :order_items, [ :order_id, :book_id ], unique: true

    add_check_constraint :order_items, "quantity > 0", name: "order_item_quantity_positive"
    add_check_constraint :order_items, "unit_price > 0", name: "order_item_unit_price_positive"
  end
end
