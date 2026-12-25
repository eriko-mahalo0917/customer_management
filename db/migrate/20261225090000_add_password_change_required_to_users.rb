class AddPasswordChangeRequiredToUsers < ActiveRecord::Migration[8.1]
  # true は仮パスワードの状態（本人がパスワードを変えるまで、ほかの画面を使えない）
  def change
    add_column :users, :password_change_required, :boolean, null: false, default: false
  end
end
