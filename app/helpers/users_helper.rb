module UsersHelper
  # 権限の選択肢を、画面に表示する名前と保存する値の組で返す（例：["管理者", "admin"]）
  def role_options
    User.roles.keys.map { |role| [ t(role, scope: :roles), role ] }
  end
end
