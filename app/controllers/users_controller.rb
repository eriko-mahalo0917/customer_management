# 利用者の管理（管理者だけが使える）
class UsersController < ApplicationController
  # 登録でも編集でも、画面から受け取る項目
  BASIC_ITEMS = [ :last_name, :first_name, :login_id, :password, :password_confirmation ]

  # どの処理の前にも、管理者かどうかを確かめる
  before_action :require_user_management
  before_action :set_user, only: %i[ edit update ]

  # 一覧
  def index
    @users = User.order(:id)
  end

  # 登録画面
  def new
    @user = User.new
  end

  # 登録
  def create
    @user = User.new(params.expect(user: BASIC_ITEMS + [ :role ]))
    # 管理者が決めたパスワードなので、最初のログインで本人に変えてもらう
    @user.password_change_required = true

    if @user.save
      redirect_to users_path, notice: "利用者を登録しました"
    else
      # 入力した内容を残したまま、登録画面をもう一度表示する
      render :new, status: :unprocessable_content
    end
  end

  # 編集画面
  def edit
  end

  # 更新（利用停止と、パスワードの再設定を含む）
  def update
    @user.assign_attributes(update_params)
    password_changed = @user.password_digest_changed?
    # ほかの人のパスワードを決めた場合は、仮パスワードにする
    @user.password_change_required = true if password_changed && !editing_self?

    if !@user.save_and_end_sessions
      render :edit, status: :unprocessable_content
    elsif password_changed && editing_self?
      terminate_session
      redirect_to new_session_path, notice: "パスワードを変更しました。新しいパスワードでログインしてください"
    else
      redirect_to users_path, notice: "利用者を更新しました"
    end
  end

  private
    def set_user
      @user = User.find(params.expect(:id))
    end

    # 自分自身を編集しているか
    def editing_self?
      @user == Current.user
    end

    # 自分自身の権限と状態は、送られてきても受け取らない
    def update_params
      items = editing_self? ? BASIC_ITEMS : BASIC_ITEMS + [ :role, :active ]
      params.expect(user: items)
    end

    def require_user_management
      deny_access unless Current.user.can_manage_users?
    end
end
