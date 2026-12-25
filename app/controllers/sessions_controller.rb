class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  # 仮パスワードの間も、ログアウトはできるようにする
  skip_before_action :require_password_change
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "ログインの操作が続いたため、一時的に止めています。3分ほど待ってから、もう一度お試しください" }

  def new
  end

  def create
    # 有効な利用者の中からだけ探す（利用停止の人はログインできない）
    if user = User.where(active: true).authenticate_by(params.permit(:login_id, :password))
      start_new_session_for user
      redirect_to root_path
    else
      redirect_to new_session_path, alert: "ログインIDまたはパスワードが違います"
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end
end
