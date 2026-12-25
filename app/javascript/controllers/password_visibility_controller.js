import { Controller } from "@hotwired/stimulus"

// パスワードの入力欄の、表示と非表示を切り替える
export default class extends Controller {
  static targets = [ "input", "button" ]

  // ボタンを押したときの処理
  toggle() {
    const isHidden = this.inputTarget.type === "password"

    // type が password なら「●」で隠れ、text なら文字が見える
    this.inputTarget.type = isHidden ? "text" : "password"
    this.buttonTarget.textContent = isHidden ? "隠す" : "表示する"
  }
}
