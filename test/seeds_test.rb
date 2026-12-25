require "test_helper"

# db/seeds.rb（最初の管理者の登録）のテスト
class SeedsTest < ActiveSupport::TestCase
  # まだ誰も登録されていない状態から始める
  setup { User.destroy_all }

  test "4つの環境変数があれば、管理者を1人登録する" do
    run_seeds("ADMIN_LAST_NAME" => "管理", "ADMIN_FIRST_NAME" => "花子", "ADMIN_LOGIN_ID" => "Admin01", "ADMIN_PASSWORD" => "Password1")

    user = User.sole
    assert_equal "管理 花子", user.full_name
    assert_equal "admin01", user.login_id
    assert user.admin?
    assert user.active?
    assert user.authenticate("Password1")
    # 本人が決めたパスワードなので、変更は必要ない
    assert_not user.password_change_required?
  end

  test "環境変数が1つでも未設定なら、何も登録しない" do
    run_seeds("ADMIN_LAST_NAME" => "管理", "ADMIN_FIRST_NAME" => "花子", "ADMIN_LOGIN_ID" => "admin01", "ADMIN_PASSWORD" => nil)

    assert_equal 0, User.count
  end

  test "管理者がすでにいれば、何も登録せず、パスワードも変えない" do
    User.create!(last_name: "管理", first_name: "花子", login_id: "admin01", password: "Password1", role: :admin)

    run_seeds("ADMIN_LAST_NAME" => "別の", "ADMIN_FIRST_NAME" => "管理者", "ADMIN_LOGIN_ID" => "admin02", "ADMIN_PASSWORD" => "Password2")

    assert_equal "admin01", User.sole.login_id
    assert User.sole.authenticate("Password1")
  end

  private
    # 環境変数を一時的に入れ替えて seeds.rb を動かし、終わったら元に戻す
    def run_seeds(variables)
      original = ENV.to_h.slice(*variables.keys)
      variables.each { |name, value| ENV[name] = value }
      capture_io { load Rails.root.join("db/seeds.rb") }
    ensure
      variables.each_key { |name| ENV[name] = original[name] }
    end
end
