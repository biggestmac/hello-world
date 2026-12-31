import { defineConfig } from 'vite'
import tailwindcss from '@tailwindcss/vite'
import { fileURLToPath, URL } from 'node:url'
export default defineConfig({
  plugins: [tailwindcss()],
  resolve: { alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) } },
  build: {
    outDir: '../web/invite',emptyOutDir:true,
    lib: {entry:'src/index.tsx',formats:['es'],fileName:()=> 'postcard.js'},
    license: {fileName:'licenses.md'}
  },
  define: {'process.env.NODE_ENV': '"production"'}
})
