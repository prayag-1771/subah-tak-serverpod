import { defineConfig, type Plugin } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

/**
 * Each page loads only its own code. This puts a short script in index.html that asks for the files of the page being
 * opened at once, instead of one round trip later when the first script has run.
 */
function askForThePageEarly(): Plugin {
  return {
    name: 'ask-for-the-page-early',
    apply: 'build',
    transformIndexHtml: {
      order: 'post',
      handler(html, { bundle }) {
        const chunks = Object.values(bundle ?? {}).filter((c) => c.type === 'chunk')
        const byFile = new Map(chunks.map((c) => [c.fileName, c]))
        const files = (file: string, seen = new Set<string>()): Set<string> => {
          if (seen.has(file)) return seen
          seen.add(file)
          for (const f of byFile.get(file)?.imports ?? []) files(f, seen)
          return seen
        }
        const pages: Record<string, string[]> = {}
        for (const c of chunks) {
          const page = c.facadeModuleId?.match(/\/src\/pages\/(\w+)\.tsx$/)?.[1]
          if (page) pages[page === 'Home' ? '' : page.toLowerCase()] = [...files(c.fileName)]
        }
        const script = `const pages=${JSON.stringify(pages)};for(const f of pages[location.pathname.split('/')[1]]||pages[''])document.head.append(Object.assign(document.createElement('link'),{rel:'modulepreload',href:'/'+f}))`
        return html.replace('<script type="module"', `<script>${script}</script>\n    <script type="module"`)
      },
    },
  }
}

export default defineConfig({
  plugins: [react(), tailwindcss(), askForThePageEarly()],
  // the web pages share the forecast engine and message templates in ../core
  server: { fs: { allow: ['..'] }, proxy: { '/api': 'http://localhost:8082' } },
  // built straight into the folder the Serverpod server serves
  build: {
    outDir: '../../subahtak_server/web/app',
    emptyOutDir: true,
    // a few files instead of twenty small ones: every request is a round trip to the server
    rolldownOptions: {
      output: {
        codeSplitting: {
          groups: [
            { name: 'base', test: /node_modules[\\/](react|react-dom|scheduler|clsx|use-sync-external-store|react-is|sonner|lenis)[\\/]/, priority: 3 },
            { name: 'charts', test: /node_modules[\\/](recharts|d3-|victory-vendor|@reduxjs|react-redux|redux|immer|reselect|es-toolkit|decimal)/, priority: 2 },
            { name: 'shared', minShareCount: 3, priority: 1 },
          ],
        },
      },
    },
  },
})
