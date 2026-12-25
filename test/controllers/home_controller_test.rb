require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "ログインしていると、トップページに自分の氏名が表示される" do
    sign_in_as(users(:operator))

    get root_path

    assert_response :success
    assert_select "p", text: "受付 太郎 さんがログイン中です。"
  end

  test "ログインしていないと、ログイン画面へ移る" do
    get root_path

    assert_redirected_to new_session_path
  end
end
