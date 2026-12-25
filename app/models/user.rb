class User < ApplicationRecord
  # 権限の判定（app/models/concerns/permissions.rb）を使えるようにする
  include Permissions

  # ログインIDに使える文字：半角の英小文字と数字だけ（大文字は、確認の前に小文字にそろえる）
  LOGIN_ID_FORMAT = /\A[a-z0-9]+\z/
  # パスワードに必要な文字：英小文字、英大文字、数字をそれぞれ1文字以上
  PASSWORD_FORMAT = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9]).*\z/

  has_secure_password
  has_many :sessions, dependent: :destroy

  # 権限の種類と、データベースに保存する番号
  # admin：管理者、staff：業務担当、accounting：経理、operator：オペレーター
  # 番号は保存済みのデータと対応しているので、後から変えない
  enum :role, { admin: 0, staff: 1, accounting: 2, operator: 3 }, validate: { allow_nil: true }

  # ログインIDは、前後の空白を取り、小文字にそろえる（大文字と小文字を区別しないため）
  normalizes :login_id, with: ->(login_id) { login_id.strip.downcase }

  # 登録や更新の前に確かめるルール
  validates :last_name, :first_name, presence: true, length: { maximum: 25 }
  validates :role, presence: true
  validates :active, inclusion: { in: [ true, false ] }
  validates :login_id, presence: true, uniqueness: true
  validates :login_id, length: { in: 4..20 },
                       format: { with: LOGIN_ID_FORMAT, message: "は半角英数字で入力してください" },
                       allow_blank: true
  # パスワードを入力したときだけ確かめる（編集で空欄なら、今のパスワードのまま）
  validates :password, length: { minimum: 8 },
                       format: { with: PASSWORD_FORMAT, message: "は英大文字、英小文字、数字をそれぞれ1文字以上含めてください" },
                       allow_nil: true
  # 編集で、確認用のパスワードだけが入力されていないかを確かめる
  validate :password_entered_with_confirmation, on: :update

  # 画面に表示する氏名（例：山田 花子）
  def full_name
    "#{last_name} #{first_name}"
  end

  # 変更を保存する。パスワードを変えた場合と利用停止にした場合は、ログイン中の状態を終了させる
  def save_and_end_sessions
    transaction do
      saved = save
      sessions.destroy_all if saved && (saved_change_to_password_digest? || !active?)
      saved
    end
  end

  # 仮パスワードを、本人が決めたパスワードに変える。変えられたら true を返す
  # current_session：今のログイン。これ以外のログインは終了させる
  def change_temporary_password(new_password:, confirmation:, current_session:)
    if new_password.blank?
      errors.add(:password, :blank)
      return false
    end

    if authenticate(new_password)
      errors.add(:password, "は仮パスワードと違うものにしてください")
      return false
    end

    self.password = new_password
    self.password_confirmation = confirmation
    return false unless valid?

    # 保存とログインの終了は、必ず両方行う（途中で失敗したら、両方取り消す）
    transaction do
      update!(password_change_required: false)
      sessions.where.not(id: current_session.id).destroy_all
    end
    true
  end

  private
    # 確認用だけが入力されていたら、パスワードの欄にエラーを付ける
    def password_entered_with_confirmation
      errors.add(:password, :blank) if password.blank? && password_confirmation.present?
    end
end
