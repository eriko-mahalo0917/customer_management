require "test_helper"

# 仮パスワードの利用者（temporary）のパスワードは「Password1」
class PasswordsControllerTest < ActionDispatch::IntegrationTest
  test "仮パスワードの間は、どの画面を開いてもパスワード変更へ移る" do
    sign_in_as(users(:temporary))

    [ root_path, users_path, new_user_path ].each do |path|
      get path
      assert_redirected_to edit_password_path
    end
  end

  test "仮パスワードの間は、利用者の登録などの操作もできない" do
    sign_in_as(users(:temporary))

    assert_no_difference "User.count" do
      post users_path, params: { user: { last_name: "山田", first_name: "花子", login_id: "yamada01", role: "staff",
                                         password: "Password1", password_confirmation: "Password1" } }
    end

    assert_redirected_to edit_password_path
  end

  test "パスワード変更の画面が表示され、ほかの画面へのメニューは出ない" do
    sign_in_as(users(:temporary))

    get edit_password_path

    assert_response :success
    assert_select "h1", text: "パスワードの変更"
    assert_select "input[type=password] + button[type=button]", text: "表示する", count: 2
    assert_select "nav a", count: 0
    assert_select "nav button", text: "ログアウト"
  end

  test "仮パスワードの間も、ログアウトはできる" do
    sign_in_as(users(:temporary))

    delete session_path

    assert_redirected_to new_session_path
    assert_equal 0, users(:temporary).sessions.count
  end

  test "変更すると、新しいパスワードになり、ほかの画面を使える" do
    sign_in_as(users(:temporary))

    change_password "NewPassword1", "NewPassword1"

    assert_redirected_to root_path
    assert_equal "パスワードを変更しました", flash[:notice]
    assert users(:temporary).reload.authenticate("NewPassword1")
    get users_path
    assert_response :success
  end

  test "変更すると、ほかのPCでのログインは終了し、今のログインは残る" do
    other_session = users(:temporary).sessions.create!
    sign_in_as(users(:temporary))
    current_session = Current.session

    change_password "NewPassword1", "NewPassword1"

    assert_equal [ current_session.id ], users(:temporary).sessions.ids
    assert_not Session.exists?(other_session.id)
  end

  test "仮パスワードと同じものには変えられない" do
    assert_change_rejected "Password1", "Password1", "パスワードは仮パスワードと違うものにしてください"
  end

  test "空欄では変えられない" do
    assert_change_rejected "", "", "パスワードを入力してください"
  end

  test "確認用と違うと変えられない" do
    assert_change_rejected "NewPassword1", "NewPassword2", "パスワード（確認）とパスワードの入力が一致しません"
  end

  test "ルールに合わないものには変えられない" do
    assert_change_rejected "newpassword1", "newpassword1", "パスワードは英大文字、英小文字、数字をそれぞれ1文字以上含めてください"
  end

  test "仮パスワードではない人が開くと、トップページへ移る" do
    sign_in_as(users(:operator))

    get edit_password_path
    assert_redirected_to root_path

    change_password "NewPassword1", "NewPassword1"
    assert_redirected_to root_path
    assert users(:operator).reload.authenticate("Password1")
  end

  private
    def change_password(password, confirmation)
      patch password_path, params: { user: { password: password, password_confirmation: confirmation } }
    end

    # 変更できず、エラーが表示され、仮パスワードのままであることを確かめる
    def assert_change_rejected(password, confirmation, message)
      sign_in_as(users(:temporary))

      change_password password, confirmation

      assert_response :unprocessable_content
      assert_select "li", text: message
      assert_select "nav a", count: 0
      user = users(:temporary).reload
      assert user.authenticate("Password1")
      assert user.password_change_required?
    end
end
