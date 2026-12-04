import { Controller } from "@hotwired/stimulus"
import { loadDefaultJapaneseParser } from "budoux"

// 日本語の改行を整える
// 1. 「…」で囲まれた言葉は途中で折らない（長いときは「、」の後だけで折る）
// 2. それ以外は「文節」で改行させる（「アプ／リ」のような変な改行を防ぐ）
const parser = loadDefaultJapaneseParser()
// 「…」のすぐ後ろの助詞（が・を・は など1文字）もくっつけて、「」と助詞の間で折れないようにする
const QUOTE = /「[^「」\n]{1,40}」[がをはにでともへの]?/g
const MAX_CHUNK = 18 // これより長い塊は1行に収まらない恐れがあるので、くっつけない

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
    this.keepQuotesTogether()
    this.element.querySelectorAll("h1, h2, h3, p, li, span, a, button, label, summary, strong, dt, dd").forEach((el) => {
      if (el.dataset.budoux === "done" || el.closest(".nw")) return
      if ([...el.childNodes].some((n) => n.nodeType === Node.TEXT_NODE && n.textContent.trim())) {
        parser.applyToElement(el)
        el.dataset.budoux = "done"
      }
    })
  }

  // 「…」を折れない塊（span.nw）にする。「、」があれば、その後ろでだけ折れるように分ける
  keepQuotesTogether() {
    const walker = document.createTreeWalker(this.element, NodeFilter.SHOW_TEXT, {
      acceptNode: (node) => {
        const parent = node.parentElement
        if (!parent || parent.closest("script, style, textarea, .nw")) return NodeFilter.FILTER_REJECT
        QUOTE.lastIndex = 0
        return QUOTE.test(node.textContent) ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_REJECT
      },
    })
    const targets = []
    while (walker.nextNode()) targets.push(walker.currentNode)

    targets.forEach((node) => {
      const text = node.textContent
      const fragment = document.createDocumentFragment()
      let last = 0
      text.replace(QUOTE, (quote, index) => {
        if (index > last) fragment.append(text.slice(last, index))
        quote.split(/(?<=、)/).forEach((chunk) => {
          if (chunk.length > MAX_CHUNK) {
            fragment.append(chunk)
          } else {
            const span = document.createElement("span")
            span.className = "nw"
            span.textContent = chunk
            fragment.append(span)
          }
        })
        last = index + quote.length
      })
      if (last < text.length) fragment.append(text.slice(last))
      node.replaceWith(fragment)
    })
  }
}
