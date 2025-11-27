/// <reference types="vitest" />

import legacy from '@vitejs/plugin-legacy'
import vue from '@vitejs/plugin-vue'
import path from 'path'
import { defineConfig } from 'vite'

// https://vitejs.dev/config/
export default defineConfig(() => {
  const enableLegacy = process.env.VITE_ENABLE_LEGACY !== 'false'

  return {
    plugins: [
      vue(),
      ...(enableLegacy ? [legacy()] : [])
    ],
    build: {
      emptyOutDir: process.env.VITE_EMPTY_OUT_DIR !== 'false'
    },
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
      },
    },
    test: {
      globals: true,
      environment: 'jsdom'
    }
  }
})
