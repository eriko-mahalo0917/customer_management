require "test_helper"

# 利用者の編集、利用停止、パスワードの再設定のテスト
class UsersEditTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @operator = users(:operator)
    # 編集される側のオペレーターも、ほかのPCでログイン中にしておく
    @operator.sessions.create!
    sign_in_as(@admin)
  end

  test "編集画面に、今の内容が表示される" do
    get edit_user_path(@operator)

    assert_response :success
    assert_select "input[name='user[last_name]'][value='受付']"
    assert_select "select[name='user[role]'] option[selected]", text: "オペレーター"
    assert_select "select[name='user[active]'] option[selected]", text: "有効"
  end

  test "氏名、ログインID、権限を変えられる。パスワードが空欄なら、パスワードとログイン状態は変わらない" do
    update_user @operator, last_name: "業務", first_name: "五郎", login_id: "staff05", role: "staff",
                           password: "", password_confirmation: ""

    assert_redirected_to users_path
    assert_equal "利用者を更新しました", flash[:notice]
    @operator.reload
    assert_equal "業務 五郎", @operator.full_name
    assert_equal "staff05", @operator.login_id
    assert @operator.staff?
    assert @operator.authenticate("Password1")
    assert_not @operator.password_change_required?
    assert_equal 1, @operator.sessions.count
  end

  test "利用停止にすると、ログイン中の状態が終了する" do
    update_user @operator, active: "false"

    assert_not @operator.reload.active?
    assert_equal 0, @operator.sessions.count
  end

  test "停止した利用者を、有効に戻せる" do
    update_user users(:suspended), active: "true"

    assert users(:suspended).reload.active?
  end

  test "パスワードを再設定すると、仮パスワードになり、ログイン中の状態が終了する" do
    update_user @operator, password: "NewPassword1", password_confirmation: "NewPassword1"

    @operator.reload
    assert @operator.authenticate("NewPassword1")
    assert @operator.password_change_required?
    assert_equal 0, @operator.sessions.count
  end

  test "確認用のパスワードだけを入力すると、エラーになり更新されない" do
    update_user @operator, last_name: "変更", password: "", password_confirmation: "NewPassword1"

    assert_response :unprocessable_content
    assert_select "li", text: "パスワードを入力してください", count: 1
    @operator.reload
    assert_equal "受付", @operator.last_name
    assert @operator.authenticate("Password1")
  end

  test "入力に誤りがあると更新されず、ログイン状態も変わらない" do
    update_user @operator, last_name: "", password: "NewPassword1", password_confirmation: "NewPassword1"

    assert_response :unprocessable_content
    assert_select "li", text: "姓を入力してください"
    @operator.reload
    assert_equal "受付", @operator.last_name
    assert @operator.authenticate("Password1")
    assert_equal 1, @operator.sessions.count
  end

  test "自分の編集画面には、権限と状態の欄が出ない" do
    get edit_user_path(@admin)

    assert_select "input[name='user[last_name]']"
    assert_select "select", count: 0
  end

  test "自分の権限と状態は、直接送られても変わらない" do
    update_user @admin, last_name: "変更", role: "operator", active: "false"

    @admin.reload
    assert_equal "変更", @admin.last_name
    assert @admin.admin?
    assert @admin.active?
  end

  test "自分のパスワードを変えると、ログアウトする。仮パスワードにはならない" do
    update_user @admin, password: "NewPassword1", password_confirmation: "NewPassword1"

    assert_redirected_to new_session_path
    assert_equal "パスワードを変更しました。新しいパスワードでログインしてください", flash[:notice]
    @admin.reload
    assert @admin.authenticate("NewPassword1")
    assert_not @admin.password_change_required?
    assert_equal 0, @admin.sessions.count
  end

  test "管理者以外は、編集画面を開けず、更新もできない" do
    sign_in_as(users(:staff))

    get edit_user_path(@operator)
    assert_redirected_to root_path

    update_user @operator, role: "admin"
    assert_redirected_to root_path
    assert @operator.reload.operator?
  end

  private
    def update_user(user, **attributes)
      patch user_path(user), params: { user: attributes }
    end
end
