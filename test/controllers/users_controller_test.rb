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
end
