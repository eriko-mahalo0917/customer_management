# 利用者の管理（管理者だけが使える）
class UsersController < ApplicationController
  # どの処理の前にも、管理者かどうかを確かめる
  before_action :require_user_management

  # 一覧
  def index
    @users = User.order(:id)
  end

  private
    def require_user_management
      deny_access unless Current.user.can_manage_users?
    end
end
