# 利用者の管理（管理者だけが使える）
class UsersController < ApplicationController
  # どの処理の前にも、管理者かどうかを確かめる
  before_action :require_user_management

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
    @user = User.new(user_params)
    # 管理者が決めたパスワードなので、最初のログインで本人に変えてもらう
    @user.password_change_required = true

    if @user.save
      redirect_to users_path, notice: "利用者を登録しました"
    else
      # 入力した内容を残したまま、登録画面をもう一度表示する
      render :new, status: :unprocessable_content
    end
  end

  private
    # 画面から受け取ってよい項目だけを取り出す
    def user_params
      params.expect(user: [ :last_name, :first_name, :login_id, :role, :password, :password_confirmation ])
    end

    def require_user_management
      deny_access unless Current.user.can_manage_users?
    end
end
