class EnforceUserRole < ActiveRecord::Migration[8.1]
  def change
    change_column_default :users, :role, "general_user"
    change_column_null :users, :role, false
  end
end
