import { Controller } from "@hotwired/stimulus"

// Web Push 通知を有効にする
export default class extends Controller {
  static targets = ["status"]

  connect() {
    if (!("serviceWorker" in navigator) || !("PushManager" in window)) {
      this.show("この画面では通知が使えません。ホーム画面に追加したアプリから開いてください。")
      return
    }
    if (Notification.permission === "granted") this.show("通知はONになっています ✅")
  }

  async enable() {
    const key = document.querySelector('meta[name="vapid-public-key"]')?.content
    if (!key) {
      this.show("通知の準備がまだです（サーバーにVAPIDキーが未設定）")
      return
    }
    try {
      const permission = await Notification.requestPermission()
      if (permission !== "granted") {
        this.show("通知が許可されませんでした")
        return
      }
      const registration = await navigator.serviceWorker.register("/service-worker")
      await navigator.serviceWorker.ready
      const subscription =
        (await registration.pushManager.getSubscription()) ||
        (await registration.pushManager.subscribe({
          userVisibleOnly: true,
          applicationServerKey: this.urlBase64ToUint8Array(key),
        }))
      const token = document.querySelector('meta[name="csrf-token"]')?.content
      await fetch("/push_subscriptions", {
        method: "POST",
        headers: { "Content-Type": "application/json", "X-CSRF-Token": token },
        body: JSON.stringify(subscription.toJSON()),
      })
      this.show("通知はONになっています ✅")
    } catch (e) {
      this.show(`通知の設定に失敗しました：${e.message}`)
    }
  }

  show(text) {
    if (this.hasStatusTarget) this.statusTarget.textContent = text
  }

  urlBase64ToUint8Array(base64String) {
    const padding = "=".repeat((4 - (base64String.length % 4)) % 4)
    const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/")
    const raw = atob(base64)
    return Uint8Array.from([...raw].map((c) => c.charCodeAt(0)))
  }
}
