class AddConstraintToBooks < ActiveRecord::Migration[8.1]
  def change
     add_check_constraint :books, "published_year <=  CURRENT_DATE", name: "published_year_not_in_future"
  end
end
