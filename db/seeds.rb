# 最初の管理者を登録する。実行するコマンドは bin/rails db:seed
# 氏名、ログインID、パスワードは環境変数で受け取り、このファイルには書かない

last_name = ENV["ADMIN_LAST_NAME"]
first_name = ENV["ADMIN_FIRST_NAME"]
login_id = ENV["ADMIN_LOGIN_ID"]
password = ENV["ADMIN_PASSWORD"]

if User.admin.exists?
  puts "管理者がすでにいるため、登録しませんでした"
elsif last_name.blank? || first_name.blank? || login_id.blank? || password.blank?
  puts "ADMIN_LAST_NAME、ADMIN_FIRST_NAME、ADMIN_LOGIN_ID、ADMIN_PASSWORD のどれかが未設定のため、登録しませんでした"
else
  User.create!(last_name: last_name, first_name: first_name, login_id: login_id, password: password, role: :admin)
  puts "最初の管理者を登録しました"
end
