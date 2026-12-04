import type { GoldieConfig } from "goldie";

// App Store screenshots and preview video. Flows live in .argent/flows (store-*).
// Brand: design/brand/GUIDELINES.md (marigold background, ink text, SF Pro Rounded, plain copy).
// Uses the Debug build: the demo data and widget showcase are compiled into Debug only.
const APP_ROOT = new URL("..", import.meta.url).pathname;

const config: GoldieConfig = {
  appRoot: APP_ROOT,
  appPath: APP_ROOT + ".build/Build/Products/Debug-iphonesimulator/CortexTodo.app",
  bundleId: "com.hikmetduran.CortexTodo",
  devices: ["iphone-6.9"],
  locales: ["en-US"],
  appearance: "light",
  frame: { variant: { "iphone-6.9": "17-pro-silver" } },
  theme: {
    background: "#FFC229",
    headlineColor: "#1D1B16",
    subheadColor: "#4A4232",
    fontFamily: '"DM Sans", system-ui, sans-serif',   // bundled with goldie, OFL; see design/brand/GUIDELINES.md
    copyHeightRatio: 0.24,
    deviceWidthRatio: 0.8,
    // Quiet, consistent strip: one hero, then the same composition. No tilts.
    template: ["hero", "classic", "classic", "classic"],
    layout: "classic",
  },
  store: {
    name: "Cortex Todo: List Widget",
    subtitle: { "en-US": "Tasks on Home & Lock Screen" },
    developer: "Hikmet Duran",
    category: "Productivity",
    ageRating: "4+",
    price: "Free",
    description: { "en-US": "Cortex Todo keeps your todo list on your Home Screen, and fits as many todos there as possible.\n\nMost list widgets show one todo per line, so a few long ones fill the space. Cortex Todo packs short todos side by side as small chips. A medium widget holds about seven; a large one, more than twenty. Anything that doesn't fit shows as \"+N more\", so you always know what's left." },
  },
  scenes: [
    {
      kind: "screenshot", id: "widgets", flow: "store-01-widgets",
      headline: { "en-US": "Fit more todos on your Home Screen" },
      subhead: { "en-US": "The widget packs them side by side." },
    },
    {
      kind: "screenshot", id: "list", flow: "store-02-list",
      headline: { "en-US": "Check off tasks in one tap" },
      subhead: { "en-US": "A plain to-do list. Nothing to set up." },
    },
    {
      kind: "screenshot", id: "archive", flow: "store-03-archive",
      headline: { "en-US": "Done todos archive themselves" },
      subhead: { "en-US": "Three days after you finish them. Tap one to bring it back." },
    },
    {
      kind: "screenshot", id: "add", flow: "store-04-add",
      headline: { "en-US": "Press Return for the next todo" },
      subhead: { "en-US": "No account, no tracking. Your todos stay on your iPhone." },
    },
    {
      kind: "preview", id: "preview",
      segments: [
        { id: "add", flow: "store-preview-01-add" },
        { id: "finish", flow: "store-preview-02-finish" },
        { id: "archive", flow: "store-preview-03-archive" },
      ],
    },
  ],
};

export default config;
