/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{svelte,js,ts}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Google Sans', 'Google Sans Text', 'Product Sans', 'system-ui', 'sans-serif'],
      },
    },
  },
  // Disable GPU filter plugins we don't use. This keeps backdrop-filter / filter
  // (which composite badly in FiveM's CEF) out of the output entirely, including
  // their otherwise-inert reset variables.
  corePlugins: {
    filter: false,
    backdropFilter: false,
    backdropBlur: false,
    backdropBrightness: false,
    backdropContrast: false,
    backdropGrayscale: false,
    backdropHueRotate: false,
    backdropInvert: false,
    backdropOpacity: false,
    backdropSaturate: false,
    backdropSepia: false,
    blur: false,
    brightness: false,
    contrast: false,
    grayscale: false,
    hueRotate: false,
    invert: false,
    saturate: false,
    sepia: false,
    dropShadow: false,
  },
  plugins: [],
}
