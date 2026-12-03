// 沈没観測所のプッシュ通知
self.addEventListener("push", (event) => {
  const data = event.data ? event.data.json() : {}
  event.waitUntil(
    self.registration.showNotification(data.title || "沈没観測所", {
      body: data.body || "",
      icon: "/icon.png",
      data: { path: data.path || "/" },
    })
  )
})

self.addEventListener("notificationclick", (event) => {
  event.notification.close()
  const path = event.notification.data.path || "/"
  event.waitUntil(
    clients.matchAll({ type: "window" }).then((list) => {
      for (const client of list) {
        if (new URL(client.url).pathname === path && "focus" in client) return client.focus()
      }
      if (clients.openWindow) return clients.openWindow(path)
    })
  )
})
