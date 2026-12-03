import { Controller } from "@hotwired/stimulus"

// URLをワンタップでコピー
export default class extends Controller {
  static targets = ["source", "button"]

  async copy() {
    const text = this.sourceTarget.value || this.sourceTarget.textContent
    try {
      await navigator.clipboard.writeText(text)
    } catch (e) {
      this.sourceTarget.select?.()
      document.execCommand("copy")
    }
    const original = this.buttonTarget.textContent
    this.buttonTarget.textContent = "コピーしました！"
    setTimeout(() => (this.buttonTarget.textContent = original), 1500)
  }
}
