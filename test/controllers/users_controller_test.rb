require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "管理者には、利用者の一覧が表示される" do
    sign_in_as(users(:admin))

    get users_path

    assert_response :success
    # 利用者の人数分の行がある
    assert_select "tbody tr", count: User.count
    # 権限と状態が日本語で表示される
    assert_select "tr", text: /停止 次郎\s+suspended01\s+オペレーター\s+停止/
    assert_select "tr", text: /業務 三郎\s+staff01\s+業務担当\s+有効/
  end

  test "管理者以外が一覧を開くと、トップページへ戻される" do
    [ :staff, :accounting, :operator ].each do |name|
      sign_in_as(users(name))

      get users_path

      assert_redirected_to root_path
      assert_equal "この操作をする権限がありません", flash[:alert]
    end
  end

  test "ログインしていないと、ログイン画面へ移る" do
    get users_path

    assert_redirected_to new_session_path
  end

  test "登録画面が表示される" do
    sign_in_as(users(:admin))

    get new_user_path

    assert_response :success
    assert_select "h1", text: "利用者の登録"
    # 権限の選択肢は「選択してください」と4つの権限
    assert_select "select[name='user[role]'] option", count: 5
    # パスワードと確認用の、それぞれに表示ボタンがある
    assert_select "input[type=password] + button[type=button]", text: "表示する", count: 2
  end

  test "管理者は、利用者を登録できる" do
    sign_in_as(users(:admin))

    post users_path, params: { user: new_user_params }

    assert_redirected_to users_path
    assert_equal "利用者を登録しました", flash[:notice]
    user = User.find_by!(login_id: "yamada01")
    assert_equal "山田 花子", user.full_name
    assert user.staff?
    assert user.active?
    assert user.authenticate("Password1")
    # 管理者が決めたパスワードなので、本人の変更が必要になる
    assert user.password_change_required?
  end

  test "入力に誤りがあると登録されず、登録画面にエラーが表示される" do
    sign_in_as(users(:admin))

    assert_no_difference "User.count" do
      post users_path, params: { user: new_user_params.merge(last_name: "", login_id: "operator01") }
    end

    assert_response :unprocessable_content
    assert_select "li", text: "姓を入力してください"
    assert_select "li", text: "ログインIDはすでに存在します"
  end

  test "確認用のパスワードが違うと登録されない" do
    sign_in_as(users(:admin))

    assert_no_difference "User.count" do
      post users_path, params: { user: new_user_params.merge(password_confirmation: "Password2") }
    end

    assert_response :unprocessable_content
    assert_select "li", text: "パスワード（確認）とパスワードの入力が一致しません"
  end

  test "一覧にない権限を送られても登録されない" do
    sign_in_as(users(:admin))

    assert_no_difference "User.count" do
      post users_path, params: { user: new_user_params.merge(role: "unknown") }
    end

    assert_response :unprocessable_content
  end

  test "管理者以外は、登録画面を開けず、登録もできない" do
    sign_in_as(users(:staff))

    get new_user_path
    assert_redirected_to root_path

    assert_no_difference "User.count" do
      post users_path, params: { user: new_user_params }
    end
    assert_redirected_to root_path
  end

  private
    # 登録画面で入力する、正しい内容
    def new_user_params
      { last_name: "山田", first_name: "花子", login_id: "yamada01", role: "staff",
        password: "Password1", password_confirmation: "Password1" }
    end
end
