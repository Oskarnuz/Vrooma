// Entry point for the build script
import "@hotwired/turbo-rails"
import "./controllers"

// Bootstrap JS
import * as bootstrap from "bootstrap"

// Make bootstrap available globally for inline usage
window.bootstrap = bootstrap

// Re-initialize Bootstrap tooltips & popovers on Turbo navigation
document.addEventListener("turbo:load", () => {
  // Tooltips
  document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach(el => {
    new bootstrap.Tooltip(el)
  })
  // Popovers
  document.querySelectorAll('[data-bs-toggle="popover"]').forEach(el => {
    new bootstrap.Popover(el)
  })
})

// Auto-dismiss flash alerts after 4 seconds
document.addEventListener("turbo:load", () => {
  setTimeout(() => {
    document.querySelectorAll(".flash-alert").forEach(el => {
      const bsAlert = bootstrap.Alert.getOrCreateInstance(el)
      bsAlert.close()
    })
  }, 4000)
})
