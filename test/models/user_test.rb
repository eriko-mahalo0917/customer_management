require "test_helper"

class UserTest < ActiveSupport::TestCase
  # 正しい内容の利用者を用意し、テストごとに1か所だけ変えて確かめる
  setup do
    @user = User.new(last_name: "山田", first_name: "花子", login_id: "yamada01", password: "Password1", role: :staff)
  end

  test "正しい内容なら登録できる" do
    assert @user.valid?
  end

  test "姓が空欄なら登録できない" do
    @user.last_name = ""

    assert_invalid :last_name
  end

  test "名が空欄なら登録できない" do
    @user.first_name = ""

    assert_invalid :first_name
  end

  test "姓と名は、それぞれ25文字まで" do
    @user.last_name = "あ" * 25
    @user.first_name = "あ" * 25
    assert @user.valid?

    @user.last_name = "あ" * 26
    @user.first_name = "あ" * 26
    assert_invalid :last_name
    assert_invalid :first_name
  end

  test "氏名は、姓と名を空白でつなげたもの" do
    assert_equal "山田 花子", @user.full_name
  end

  test "権限を選んでいなければ登録できない" do
    @user.role = nil

    assert_invalid :role
  end

  test "ログインIDは前後の空白を取り、小文字にそろえる" do
    @user.login_id = " Yamada01 "

    assert_equal "yamada01", @user.login_id
  end

  test "ログインIDは4文字以上20文字以下" do
    @user.login_id = "a" * 3
    assert_invalid :login_id

    @user.login_id = "a" * 4
    assert @user.valid?

    @user.login_id = "a" * 20
    assert @user.valid?

    @user.login_id = "a" * 21
    assert_invalid :login_id
  end

  test "ログインIDに半角英数字以外があれば登録できない" do
    [ "yamada_01", "yamada 01", "ｙａｍａｄａ", "やまだ01" ].each do |login_id|
      @user.login_id = login_id
      assert_invalid :login_id
    end
  end

  test "ログインIDは、大文字と小文字が違うだけでも重複になる" do
    @user.login_id = "OPERATOR01"

    assert_invalid :login_id
  end

  test "パスワードは8文字以上" do
    @user.password = "Passwo1"
    assert_invalid :password

    @user.password = "Passwor1"
    assert @user.valid?
  end

  test "パスワードに英大文字、英小文字、数字のどれかがなければ登録できない" do
    [ "password1", "PASSWORD1", "Passwords" ].each do |password|
      @user.password = password
      assert_invalid :password
    end
  end

  test "登録済みの利用者は、パスワードを入力しなくても更新できる" do
    assert users(:operator).update(last_name: "山田", password: "")
    assert users(:operator).reload.authenticate("Password1")
  end

  private
    # @user が登録できず、指定した項目にエラーが付くことを確かめる
    def assert_invalid(attribute)
      assert_not @user.valid?
      assert @user.errors[attribute].any?, "#{attribute} にエラーが付いていない"
    end
end
