import { Controller } from "@hotwired/stimulus"
import { loadDefaultJapaneseParser } from "budoux"

// 日本語の文章を「文節」で改行させる（「アプ／リ」のような変な改行を防ぐ）
const parser = loadDefaultJapaneseParser()

export default class extends Controller {
  connect() {
    this.apply = this.apply.bind(this)
    this.apply()
    document.addEventListener("turbo:morph", this.apply)
    document.addEventListener("turbo:frame-render", this.apply)
  }

  disconnect() {
    document.removeEventListener("turbo:morph", this.apply)
    document.removeEventListener("turbo:frame-render", this.apply)
  }

  apply() {
    this.element.querySelectorAll("h1, h2, h3, p, li, span, a, button, label, summary, strong, input[type=submit]").forEach((el) => {
      if (el.dataset.budoux === "done") return
      if (el.tagName === "INPUT") return
      if ([...el.childNodes].some((n) => n.nodeType === Node.TEXT_NODE && n.textContent.trim())) {
        parser.applyToElement(el)
        el.dataset.budoux = "done"
      }
    })
  }
}
