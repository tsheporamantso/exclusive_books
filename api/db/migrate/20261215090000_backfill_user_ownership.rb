
class BackfillUserOwnership < ActiveRecord::Migration[8.1]
  def up
    if legacy_records?
      legacy_user_id = find_legacy_user_id

      execute <<~SQL
        UPDATE authors
        SET user_id = #{legacy_user_id};
      SQL

      execute <<~SQL
        UPDATE books
        SET user_id = #{legacy_user_id};
      SQL
    end

    verify_ownership!

    change_column_null :authors, :user_id, false
    change_column_null :books, :user_id, false
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def legacy_records?
    result = select_value(<<~SQL)
      SELECT EXISTS (SELECT 1 FROM authors)
          OR EXISTS (SELECT 1 FROM books)
    SQL

    result == true || result.to_s == "t"
  end

  def find_legacy_user_id
    legacy_user_email = ENV.fetch("LEGACY_USER_EMAIL") do
      raise "LEGACY_USER_EMAIL must be set when legacy records exist"
    end

    matching_users = select_values(<<~SQL)
      SELECT id
      FROM users
      WHERE LOWER(email) = LOWER(#{quote(legacy_user_email)})
    SQL

    unless matching_users.one?
      raise "Expected exactly one legacy user, found #{matching_users.size}"
    end

    matching_users.first.to_i
  end

  def verify_ownership!
    checks = {
      "authors with missing ownership" =>
        "SELECT EXISTS (SELECT 1 FROM authors WHERE user_id IS NULL)",

      "books with missing ownership" =>
        "SELECT EXISTS (SELECT 1 FROM books WHERE user_id IS NULL)",

      "books with mismatched ownership" => <<~SQL
        SELECT EXISTS (
          SELECT 1
          FROM books
          INNER JOIN authors ON authors.id = books.author_id
          WHERE books.user_id <> authors.user_id
        )
      SQL
    }

    checks.each do |message, query|
      result = select_value(query)

      raise message if result == true || result.to_s == "t"
    end
  end
end
