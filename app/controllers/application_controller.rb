class ApplicationController < ActionController::Base
  include Authentication
  include Authorization
  # ログインの確認の後に、仮パスワードのままではないかを確かめる
  before_action :require_password_change

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    # 仮パスワードの間は、どの画面を開いてもパスワード変更へ移す
    def require_password_change
      redirect_to edit_password_path if Current.user&.password_change_required?
    end
end
