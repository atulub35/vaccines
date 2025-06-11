import { defineConfig } from 'vite'
import RubyPlugin from 'vite-plugin-ruby'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [
    RubyPlugin(),
    vue(),
  ],
  build: {
    rollupOptions: {
      input: {
        main: 'app/frontend/entrypoints/main.js',
        auth: 'app/frontend/entrypoints/auth.js'
      }
    }
  }
})
