class ChangePublishedYearToString < ActiveRecord::Migration[8.1]
  def change
    change_column :books, :published_year, :string
  end
end
