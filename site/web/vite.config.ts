import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

export default defineConfig({
  plugins: [react(), tailwindcss()],
  // the web pages share the forecast engine and message templates in ../core
  server: { fs: { allow: ['..'] }, proxy: { '/api': 'http://localhost:8082' } },
  // built straight into the folder the Serverpod server serves
  build: { outDir: '../../subahtak_server/web/app', emptyOutDir: true },
})
