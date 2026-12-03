class ChangeColumnPublishedYear < ActiveRecord::Migration[8.1]
  def up 
    change_column :books, :published_year, :date, using: "TO_DATE(published_year, 'YYYY')"
  end

  def down
    change_column :books, :published_year, :string
  end
end
