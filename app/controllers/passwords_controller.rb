# 仮パスワードを、本人のパスワードに変える
class PasswordsController < ApplicationController
  # この画面は、仮パスワードの間も使えるようにする
  skip_before_action :require_password_change
  before_action :require_temporary_password

  # 変更画面
  def edit
    @user = Current.user
  end

  # 変更
  def update
    @user = Current.user

    if @user.change_temporary_password(**password_params, current_session: Current.session)
      redirect_to root_path, notice: "パスワードを変更しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    # 画面から受け取った、新しいパスワードと確認用のパスワード
    def password_params
      input = params.expect(user: [ :password, :password_confirmation ])
      { new_password: input[:password].to_s, confirmation: input[:password_confirmation].to_s }
    end

    # 仮パスワードではない人は、トップページへ移す
    def require_temporary_password
      redirect_to root_path unless Current.user.password_change_required?
    end
end
