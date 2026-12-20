class AddConstraintsToAuthor < ActiveRecord::Migration[8.1]
  def change
    change_column_null :authors, :first_name, false
    change_column_null :authors, :last_name, false

    add_index :authors, :email, unique: true

    add_check_constraint :authors, "date_of_birth <= CURRENT_DATE", name: "dob_not_in_future"
    add_check_constraint :authors, "email ~* '^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$'", name: "email_format_check"
  end
end
