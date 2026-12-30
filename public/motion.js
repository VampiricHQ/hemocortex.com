const scene = document.querySelector("video")
const control = document.querySelector(".motion")
const artwork = document.querySelectorAll("[data-animated]")
const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)")
const reduceData = matchMedia("(prefers-reduced-data: reduce)")
/** @type {(EventTarget & { saveData?: boolean }) | undefined} */
const connection = navigator.connection

for (const image of artwork) image.dataset.still = image.src

function showMotion(playing) {
  control.textContent = playing ? "Pause animation" : "Play animation"
  control.classList.toggle("playing", playing)
  for (const image of artwork) {
    image.src = playing ? image.dataset.animated : image.dataset.still
  }
}

function play() {
  if (!scene.src) scene.src = scene.dataset.src
  scene.play().catch(() => showMotion(false))
}

function followPreferences() {
  if (reduceMotion.matches || reduceData.matches || connection?.saveData) {
    scene.pause()
    scene.removeAttribute("src")
    scene.load()
    showMotion(false)
  } else {
    play()
  }
}

control.addEventListener("click", () => scene.paused ? play() : scene.pause())
scene.addEventListener("play", () => showMotion(true))
scene.addEventListener("pause", () => showMotion(false))
scene.addEventListener("error", () => {
  showMotion(false)
  control.hidden = true
})
reduceMotion.addEventListener("change", followPreferences)
reduceData.addEventListener("change", followPreferences)
connection?.addEventListener("change", () => {
  if (connection.saveData) followPreferences()
})
control.hidden = false
followPreferences()
