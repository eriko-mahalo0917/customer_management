class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  # 権限の種類と、データベースに保存する番号
  # admin：管理者、staff：業務担当、accounting：経理、operator：オペレーター
  # 番号は保存済みのデータと対応しているので、後から変えない
  enum :role, { admin: 0, staff: 1, accounting: 2, operator: 3 }

  # ログインIDは、前後の空白を取り、小文字にそろえる（大文字と小文字を区別しないため）
  normalizes :login_id, with: ->(login_id) { login_id.strip.downcase }
end
