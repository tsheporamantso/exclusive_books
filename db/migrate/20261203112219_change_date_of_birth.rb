class ChangeDateOfBirth < ActiveRecord::Migration[8.1]
  def change
    change_column_null :authors, :date_of_birth, false
  end
end
