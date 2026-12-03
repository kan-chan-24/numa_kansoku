import { Controller } from "@hotwired/stimulus"

// フラッシュを数秒で消す
export default class extends Controller {
  connect() {
    this.timer = setTimeout(() => this.element.remove(), 3500)
  }
  disconnect() {
    clearTimeout(this.timer)
  }
}
