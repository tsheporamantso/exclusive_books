class AddIndexToBooksCategory < ActiveRecord::Migration[8.1]
  def change
    add_index :books, :category
  end
end
