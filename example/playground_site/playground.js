"use strict";
const options = {
  view: { workspace: "Workspace", components: "Components", motion: "Motion" },
  preset: {
    softSurface: "Soft Surface",
    studio: "Studio",
    outlined: "Outlined",
    tonal: "Tonal",
    flat: "Flat",
    layered: "Layered Outline",
  },
  mode: { light: "Light", dark: "Dark" },
  radius: { original: "Original", 8: "8 dp", 4: "4 dp", 0: "Square" },
  scene: {
    press: "Press feedback",
    progress: "Animated value",
    expand: "Expand a card",
    list: "List changes",
    reveal: "Reveal details",
    recovery: "Loading and recovery",
  },
};
const groups = {
  cards: "Cards",
  controls: "Controls",
  fields: "Fields",
  tabs: "Tabs",
  menus: "Menus",
};
const finishes = { preset: "Use preset", tonal: "Tonal", outlined: "Outlined" };
for (const key of Object.keys(groups)) {
  options[key] =
    key === "tabs" ? { ...finishes, underline: "Underline" } : finishes;
}
const defaults = Object.fromEntries(
  Object.entries(options).map(([k, v]) => [k, Object.keys(v)[0]]),
);
defaults.radius = "original";
const settings = { ...defaults };
const query = new URLSearchParams(location.search);
for (const [key, value] of query) {
  if (Object.hasOwn(options, key) && Object.hasOwn(options[key], value))
    settings[key] = value;
}
const byId = (id) => document.getElementById(id);
const selectors = new Map();
const toggles = new Map();
let send;
function setOption(key, value) {
  if (!Object.hasOwn(options[key], value)) return;
  settings[key] = value;
  render();
}
function addSelect(key, select) {
  // Show geometry choices from the original shape down to square.
  const entries =
    key === "radius"
      ? ["original", "8", "4", "0"].map((value) => [
          value,
          options.radius[value],
        ])
      : Object.entries(options[key]);
  for (const [value, label] of entries) select.add(new Option(label, value));
  select.addEventListener("change", () => setOption(key, select.value));
  selectors.set(key, select);
}
for (const key of ["preset", "radius", "scene"]) addSelect(key, byId(key));
for (const [key, label] of Object.entries(groups)) {
  const row = document.createElement("div");
  const name = document.createElement("label");
  const select = document.createElement("select");
  select.id = key;
  name.htmlFor = key;
  name.textContent = label;
  row.append(name, select);
  byId("groups").append(row);
  addSelect(key, select);
}
for (const [key, container] of [
  ["view", "views"],
  ["mode", "mode"],
]) {
  const buttons = [];
  for (const [value, label] of Object.entries(options[key])) {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = label;
    button.value = value;
    button.addEventListener("click", () => setOption(key, value));
    byId(container).append(button);
    buttons.push(button);
  }
  toggles.set(key, buttons);
}
const mobile = matchMedia("(max-width:710px)");
byId("settings").open = !mobile.matches;
mobile.addEventListener("change", (event) => {
  byId("settings").open = !event.matches;
});
// Keep the scene picker visible on mobile even with appearance settings collapsed.
byId("views").after(byId("motion-settings"));
byId("reset").addEventListener("click", () => {
  const { view } = settings;
  Object.assign(settings, defaults, { view });
  render();
});
function render() {
  for (const [key, select] of selectors) select.value = settings[key];
  for (const [key, buttons] of toggles) {
    for (const button of buttons)
      button.setAttribute(
        "aria-pressed",
        String(button.value === settings[key]),
      );
  }
  byId("motion-settings").hidden = settings.view !== "motion";
  byId("caption-view").textContent =
    settings.view === "motion"
      ? options.scene[settings.scene]
      : options.view[settings.view];
  byId("caption-theme").textContent =
    options.preset[settings.preset] + " · " + options.mode[settings.mode];
  const url = new URL(location.href);
  for (const key of Object.keys(defaults)) {
    if (defaults[key] === settings[key]) url.searchParams.delete(key);
    else url.searchParams.set(key, settings[key]);
  }
  history.replaceState(null, "", url);
  if (send) send(JSON.stringify(settings));
}
// The frame is our same-origin Flutter build. Send validated settings without
// navigating the frame, so open menus, edits and scroll position survive.
window.softUiPlayground = {
  connect(callback) {
    send = callback;
    send(JSON.stringify(settings));
  },
  ready() {
    byId("loading").hidden = true;
  },
  setAppearance(mode) {
    setOption("mode", mode);
  },
};
render();
byId("preview").src = "preview/";
setTimeout(() => {
  if (byId("loading").hidden) return;
  const retry = document.createElement("button");
  retry.textContent = "Reload preview";
  retry.onclick = () => location.reload();
  byId("loading").replaceChildren(
    "The preview is taking longer to load.",
    retry,
  );
}, 35000);
