require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "ログインIDは前後の空白を取り、小文字にそろえる" do
    user = User.new(login_id: " Yamada01 ")

    assert_equal "yamada01", user.login_id
  end
end
