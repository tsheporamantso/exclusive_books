class AddPublishedYearToBooks < ActiveRecord::Migration[8.1]
  def change
    add_column :books, :published_year, :integer
  end
end
