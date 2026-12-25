class CreateUsers < ActiveRecord::Migration[8.1]
  # 利用者（ログインする人）を保存する表を作る
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :login_id, null: false
      t.string :password_digest, null: false
      # 権限は番号で保存する。番号と権限の対応は app/models/user.rb に書く
      t.integer :role, null: false
      # true は有効、false は利用停止
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    # 同じログインIDを2人が使えないようにする
    add_index :users, :login_id, unique: true
  end
end
