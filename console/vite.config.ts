import react, { reactCompilerPreset } from '@vitejs/plugin-react'
import babel from '@rolldown/plugin-babel'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vitest/config'

// The API is same-origin in every environment, so its HttpOnly session cookie just works.
const api = process.env.API_URL ?? 'http://localhost:8080'

export default defineConfig({
  plugins: [tailwindcss(), react(), babel({ presets: [reactCompilerPreset()] })],
  server: { port: 5174, proxy: { '/v1': api, '/healthz': api } },
  test: { environment: 'jsdom', setupFiles: ['./src/test-setup.ts'], css: false },
})
