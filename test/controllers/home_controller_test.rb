require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "ログインしていると、トップページに自分の氏名が表示される" do
    sign_in_as(users(:operator))

    get root_path

    assert_response :success
    assert_select "p", text: "受付 太郎 さんがログイン中です。"
  end

  test "利用者の管理のリンクは、管理者にだけ表示される" do
    sign_in_as(users(:admin))
    get root_path
    assert_select "nav a", text: "利用者の管理"

    sign_in_as(users(:operator))
    get root_path
    assert_select "nav a", text: "利用者の管理", count: 0
  end

  test "ログインしていないと、ログイン画面へ移る" do
    get root_path

    assert_redirected_to new_session_path
  end
end
