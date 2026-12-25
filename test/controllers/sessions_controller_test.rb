require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  # それぞれのテストの前に、架空の利用者（test/fixtures/users.yml）を用意する
  setup { @user = users(:operator) }

  test "ログイン画面が表示される" do
    get new_session_path

    assert_response :success
    # 日本語の見出しと、2つの入力欄がある
    assert_select "h1", text: "ログイン"
    assert_select "input[name=login_id]"
    assert_select "input[name=password]"
    # パスワードは最初は隠れていて、横に表示ボタンがある
    assert_select "input[type=password] + button[type=button]", text: "表示する", count: 1
  end

  test "正しいログインIDとパスワードでログインできる" do
    post session_path, params: { login_id: "operator01", password: "Password1" }

    assert_redirected_to root_path
    assert cookies[:session_id].present?
    assert_equal 1, @user.sessions.count
  end

  test "ログインIDは大文字で入力してもログインできる" do
    post session_path, params: { login_id: "OPERATOR01", password: "Password1" }

    assert_redirected_to root_path
    assert_equal 1, @user.sessions.count
  end

  test "パスワードが違うとログインできない" do
    post session_path, params: { login_id: "operator01", password: "Wrong1234" }

    assert_redirected_to new_session_path
    assert_equal "ログインIDまたはパスワードが違います", flash[:alert]
    assert_equal 0, @user.sessions.count
  end

  test "登録されていないログインIDではログインできない" do
    post session_path, params: { login_id: "unknown01", password: "Password1" }

    assert_redirected_to new_session_path
    assert_equal "ログインIDまたはパスワードが違います", flash[:alert]
    assert_equal 0, Session.count
  end

  test "利用停止の人は、正しいパスワードでもログインできない" do
    post session_path, params: { login_id: "suspended01", password: "Password1" }

    assert_redirected_to new_session_path
    assert_equal "ログインIDまたはパスワードが違います", flash[:alert]
    assert_equal 0, users(:suspended).sessions.count
  end

  test "ログイン前に別のページを開こうとしていても、ログイン後はトップページへ移る" do
    # ログインせずに「/?page=2」を開こうとして、ログイン画面へ移される
    get root_path(page: 2)

    post session_path, params: { login_id: "operator01", password: "Password1" }

    assert_redirected_to root_path
  end

  test "ログアウトするとログイン画面へ移り、ログインの記録が消える" do
    sign_in_as(@user)

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
    assert_equal 0, @user.sessions.count
  end
end
