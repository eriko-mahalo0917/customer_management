# 権限がない操作を止める
module Authorization
  private
    # トップページへ戻し、メッセージを表示する
    def deny_access
      redirect_to root_path, alert: "この操作をする権限がありません"
    end
end
