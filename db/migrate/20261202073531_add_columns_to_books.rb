class AddColumnsToBooks < ActiveRecord::Migration[8.1]
  def change
    add_column :books, :synopsis, :string
    add_column :books, :ratings, :integer
  end
end
