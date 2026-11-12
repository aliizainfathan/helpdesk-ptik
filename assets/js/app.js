// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/helpdesk_ptik"
import topbar from "../vendor/topbar"

let Hooks = {}

Hooks.OtpInput ={
  mounted(){
    this.el.addEventListener("input", (event) => {
      const value = event.target.value

      event.target.value = value.replace(/\D/g, "")
      if (event.target.value.length == 1) {
         const next = document.getElementById(
          `otp-${parseInt(event.target.id.split("-")[1]) + 1}`
         )
         if (next) {
          next.focus()
         }
      }
      
      this.el.addEventListener("keydown", (event) => {
        if (event.key === "Backspace" && event.target.value === ""){
          const currentIndex = parseInt(event.target.id.split("-")[1])
          const previous_element = document.getElementById(`otp-${currentIndex - 1}`)

          if (previous_element){
            previous_element.focus()
          }
        } 
      })
    })
  }

};

Hooks.StickyNavbar = {
  mounted() {
    this.handleScroll = () => {
      const scrolled = window.scrollY > 30;

      this.el.classList.toggle("top-3", scrolled);
      this.el.classList.toggle("mx-auto", scrolled);
      this.el.classList.toggle("w-[calc(100%-1rem)]", scrolled);
      this.el.classList.toggle("max-w-7xl", scrolled);
      this.el.classList.toggle("rounded-full", scrolled);
      this.el.classList.toggle("border", scrolled);
      this.el.classList.toggle("border-white/70", scrolled);
      this.el.classList.toggle("bg-white/20", scrolled);
      this.el.classList.toggle("backdrop-blur-xl", scrolled);
      this.el.classList.toggle("shadow-lg", scrolled);
      this.el.classList.toggle("px-4", scrolled);

      this.el.classList.toggle("border-b", !scrolled);
      this.el.classList.toggle("border-gray-200", !scrolled);
      this.el.classList.toggle("bg-gray-50", !scrolled);
      this.el.classList.toggle("px-10", !scrolled);

    };

    window.addEventListener("scroll", this.handleScroll);
    this.handleScroll();
  },

  destroyed() {
    window.removeEventListener("scroll", this.handleScroll);
  }
};

Hooks.ModalScrollLock = {
  mounted() {
    document.body.classList.add("overflow-hidden");
  },

  destroyed(){
    document.body.classList.remove("overflow-hidden");
  }
};

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...Hooks, ...colocatedHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

