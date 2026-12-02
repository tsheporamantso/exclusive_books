class ChangeRatingsAndSynopsis < ActiveRecord::Migration[8.1]
  def change
    change_column :books, :ratings, :decimal, precision: 3, scale: 2, null: false
    change_column_null :books, :synopsis, false
    change_column_null :books, :category, false
  end
end
