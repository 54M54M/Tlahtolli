// Pruebas unitarias del front (Vitest + Vue Test Utils + jsdom).
//   npm test               una pasada
//   npm run test:watch     se repiten al guardar
//   npm run test:coverage  con cobertura (coverage/lcov.info → SonarQube)
import { fileURLToPath, URL } from 'node:url'
import { defineConfig } from 'vitest/config'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
    plugins: [vue()],
    resolve: {
        alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) },
    },
    define: {
        __APP_VERSION__: JSON.stringify('test'),
        __APP_COMMIT__: JSON.stringify(''),
    },
    test: {
        environment: 'jsdom',
        include: ['tests/unit/**/*.spec.js'],
        setupFiles: ['tests/setup.js'],
        restoreMocks: true,
        coverage: {
            provider: 'v8',
            reporter: ['text-summary', 'lcov'],
            reportsDirectory: 'coverage',
            include: ['src/**/*.{js,vue}'],
            exclude: ['src/entry-prerender.js', 'src/main.js'],
        },
    },
})
