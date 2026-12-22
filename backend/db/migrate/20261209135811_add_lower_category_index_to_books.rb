class AddLowerCategoryIndexToBooks < ActiveRecord::Migration[8.1]
  def change
    remove_index :books, :category

    add_index :books, "LOWER(category)", name: "index_books_on_lower_category"
  end
end
