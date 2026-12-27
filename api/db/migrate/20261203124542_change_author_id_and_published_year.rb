class ChangeAuthorIdAndPublishedYear < ActiveRecord::Migration[8.1]
  def change
    change_column_null :books, :author_id, false
    change_column_null :books, :published_year, false
  end
end
