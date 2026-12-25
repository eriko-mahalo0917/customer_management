# 権限ごとに、できる操作を判定する
module Permissions
  # 顧客の登録と編集：管理者、業務担当、オペレーター
  def can_edit_customers?
    admin? || staff? || operator?
  end

  # 顧客の削除：管理者だけ
  def can_delete_customers?
    admin?
  end

  # 利用者の管理：管理者だけ
  def can_manage_users?
    admin?
  end
end
