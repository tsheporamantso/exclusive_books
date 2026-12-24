import { defineConfig } from 'vite'
import path from "path"
import react from '@vitejs/plugin-react' // or your framework plugin
import tailwindcss from '@tailwindcss/vite'

export default defineConfig({
  plugins: [
    react(),
    tailwindcss(), // <-- Must be inside the plugins: [] array
  ],
  resolve:{
    alias: {
      "@": path.resolve(__dirname, "./src")
    },
  },
})

