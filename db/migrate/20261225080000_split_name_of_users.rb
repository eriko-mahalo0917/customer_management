class SplitNameOfUsers < ActiveRecord::Migration[8.1]
  # 移し替えの間だけ使う、利用者の表の入口（アプリ側の入力ルールの影響を受けないようにする）
  class MigrationUser < ActiveRecord::Base
    self.table_name = "users"
  end

  # 氏名（name）を、姓（last_name）と名（first_name）に分ける
  def up
    # 1. 新しい列を足す。まだ中身がないので、ここでは空を許す
    add_column :users, :last_name, :string
    add_column :users, :first_name, :string
    MigrationUser.reset_column_information

    # 2. 登録済みの氏名を、最初の空白で分けて移す
    MigrationUser.find_each do |user|
      last_name, first_name = user.name.split(/[[:space:]]+/, 2)
      raise "利用者（id: #{user.id}）の氏名に空白がなく、姓と名に分けられません" if first_name.blank?

      user.update!(last_name: last_name, first_name: first_name)
    end

    # 3. 空を禁止し、使わなくなった列を消す
    change_column_null :users, :last_name, false
    change_column_null :users, :first_name, false
    remove_column :users, :name
  end

  # 元に戻すとき：姓と名をつなげて、氏名に戻す
  def down
    add_column :users, :name, :string
    MigrationUser.reset_column_information

    MigrationUser.find_each do |user|
      user.update!(name: "#{user.last_name} #{user.first_name}")
    end

    change_column_null :users, :name, false
    remove_column :users, :last_name
    remove_column :users, :first_name
  end
end
