class ChangeColumns < ActiveRecord::Migration[8.1]
  def change
    change_column :books, :title, :string, null: false
    change_column :books, :author, :string, null: false
    change_column :books, :price, :decimal, precision: 10, scale: 2
  end
end
