"use strict";
const previewUrl = new URL("preview/", document.currentScript.src);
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
  group: { Buttons: "Buttons" },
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
byId("desktop-settings").append(
  byId("controls-template").content.cloneNode(true),
);
const selectors = new Map();
const toggles = new Map();
let send;
let catalogReady = false;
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
  select.replaceChildren();
  for (const [value, label] of entries) select.add(new Option(label, value));
  select.onchange = () => setOption(key, select.value);
  selectors.set(key, select);
}
addSelect("preset", byId("quick-preset"));
addSelect("radius", byId("radius"));
for (const [key, label] of Object.entries(groups)) {
  const row = document.createElement("fieldset");
  const name = document.createElement("legend");
  name.textContent = label;
  row.append(name);
  const choices = document.createElement("div");
  choices.className = "finish-choices";
  const buttons = [];
  for (const [value, text] of Object.entries(options[key])) {
    const button = document.createElement("button");
    button.type = "button";
    button.value = value;
    button.textContent = value === "preset" ? "Preset" : text;
    button.onclick = () => setOption(key, value);
    choices.append(button);
    buttons.push(button);
  }
  row.append(choices);
  byId("groups").append(row);
  toggles.set(key, buttons);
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
const presets = [];
for (const [value, label] of Object.entries(options.preset)) {
  const button = document.createElement("button");
  button.type = "button";
  button.className = "preset";
  button.value = button.dataset.preset = value;
  button.setAttribute("aria-label", label);
  button.innerHTML =
    '<span class="sample" aria-hidden="true"><i class="mini"></i></span><span class="preset-name"></span>';
  button.lastElementChild.textContent = label;
  button.addEventListener("click", () => setOption("preset", value));
  byId("presets").append(button);
  presets.push(button);
}
toggles.set("preset", presets);
const drawer = byId("drawer");
const mobile = matchMedia("(max-width:760px)");
function positionControls() {
  if (!mobile.matches && drawer.open) drawer.close();
  byId(mobile.matches ? "mobile-settings" : "desktop-settings").append(
    byId("controls"),
  );
  byId(mobile.matches ? "mobile-settings" : "desktop-styles").append(
    byId("style-settings"),
  );
  byId(mobile.matches ? "mobile-browser" : "desktop-browser").append(
    byId("browser-controls"),
  );
}
positionControls();
mobile.addEventListener("change", positionControls);
byId("customize").onclick = () => drawer.showModal();
byId("done").onclick = () => drawer.close();
drawer.addEventListener("click", (event) => {
  if (
    event.target === drawer &&
    event.clientY < drawer.getBoundingClientRect().top
  )
    drawer.close();
});
const stage = document.querySelector(".stage");
const phone = document.querySelector(".handset");
const zoom = byId("actual-size");
function showActualSize(enabled) {
  stage.classList.toggle("actual", enabled);
  zoom.setAttribute("aria-pressed", String(enabled));
}
zoom.addEventListener("click", () =>
  showActualSize(!stage.classList.contains("actual")),
);
new ResizeObserver(([entry]) => {
  const size = entry.contentRect;
  zoom.hidden = size.width < phone.offsetWidth + 16 || mobile.matches;
  if (zoom.hidden && stage.classList.contains("actual")) showActualSize(false);
  const scale = Math.min(
    size.width / phone.offsetWidth,
    size.height / phone.offsetHeight,
    1,
  );
  phone.style.setProperty("--device-scale", String(scale));
}).observe(document.querySelector(".device-space"));
byId("reset").addEventListener("click", () => {
  const { view } = settings;
  Object.assign(settings, defaults, { view });
  render();
});
function render() {
  const neutralPage = ["softSurface", "layered"].includes(settings.preset);
  stage.style.setProperty(
    "--system-bg",
    settings.mode === "dark" ? "#151917" : neutralPage ? "#f6f6f7" : "#ffffff",
  );
  stage.style.setProperty(
    "--system-ink",
    settings.mode === "dark" ? "#f6f6f7" : "#171a17",
  );
  for (const [key, select] of selectors) select.value = settings[key];
  for (const [key, buttons] of toggles) {
    for (const button of buttons)
      button.setAttribute(
        "aria-pressed",
        String(button.value === settings[key]),
      );
  }
  byId("component-settings").hidden = settings.view !== "components";
  byId("motion-settings").hidden = settings.view !== "motion";
  byId("caption-view").textContent =
    settings.view === "motion"
      ? options.scene[settings.scene]
      : options.view[settings.view];
  byId("caption-theme").textContent =
    options.preset[settings.preset] + " · " + options.mode[settings.mode];
  const url = new URL(location.href);
  for (const key of Object.keys(defaults)) {
    if (!catalogReady && (key === "scene" || key === "group")) continue;
    if (defaults[key] === settings[key]) url.searchParams.delete(key);
    else url.searchParams.set(key, settings[key]);
  }
  history.replaceState(null, "", url);
  if (send) send(JSON.stringify(settings));
}
// The frame is our same-origin Flutter build. Send validated settings without
// navigating the frame, so open menus, edits and scroll position survive.
window.softUiPlayground = {
  catalog(json) {
    const catalog = JSON.parse(json);
    if (catalogReady) return;
    const friendly = options.scene;
    options.scene = {};
    const scene = byId("scene");
    scene.replaceChildren();
    const families = new Map();
    for (const [id, [family, title]] of Object.entries(catalog.scenes)) {
      const label = friendly[id] ? friendly[id] + " · " + title : title;
      options.scene[id] = label;
      if (!families.has(family)) {
        const group = document.createElement("optgroup");
        group.label = family;
        families.set(family, group);
        scene.append(group);
      }
      families.get(family).append(new Option(label, id));
    }
    selectors.set("scene", scene);
    scene.onchange = () => setOption("scene", scene.value);
    options.group = Object.fromEntries(
      catalog.groups.map((name) => [name, name]),
    );
    addSelect("group", byId("group"));
    for (const key of ["group", "scene"]) {
      const select = selectors.get(key);
      select.disabled = false;
      select.removeAttribute("aria-busy");
      if (Object.hasOwn(options[key], query.get(key)))
        settings[key] = query.get(key);
    }
    catalogReady = true;
    render();
  },
  setGroup(name) {
    setOption("group", name);
  },
  connect(callback) {
    send = callback;
    send(JSON.stringify(settings));
  },
  ready() {
    byId("loading").hidden = catalogReady;
  },
  setAppearance(mode) {
    setOption("mode", mode);
  },
};
render();
byId("preview").src = previewUrl.href;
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
