import { describe, it, expect, afterEach } from 'vitest'
import { i18n } from '@/i18n/index.js'
import { CHANGELOG, changelogText, isTranslated, formatChangelogDate } from '@/data/app/changelog.js'

describe('novedades en el idioma de la app', () => {
    afterEach(() => { i18n.global.locale.value = 'es' })

    it('un texto suelto es español; { es, en, pt } sale en el idioma de la app', () => {
        expect(changelogText('Hola')).toBe('Hola')
        i18n.global.locale.value = 'pt'
        expect(changelogText({ es: 'Hola', pt: 'Olá' })).toBe('Olá')
        expect(changelogText({ es: 'Hola' })).toBe('Hola')
    })

    // Cada idioma en todas las versiones desde que se agregó: inglés desde la 4.15.0, portugués desde la 4.17.0
    it.each([['en', '4.15.0'], ['pt', '4.17.0']])('%s: todas las versiones desde la %s', (l, desde) => {
        const i = CHANGELOG.findIndex((r) => r.version === desde)
        for (const r of CHANGELOG.slice(0, i + 1)) expect(isTranslated(r, l), r.version).toBe(true)
        expect(isTranslated(CHANGELOG[i + 1], l)).toBe(false)
    })

    it('fechas con el formato de cada idioma', () => {
        expect(formatChangelogDate('2026-12-18')).toBe('18 de diciembre de 2026')
        i18n.global.locale.value = 'en'
        expect(formatChangelogDate('2026-12-18')).toBe('December 18, 2026')
        i18n.global.locale.value = 'pt'
        expect(formatChangelogDate('2026-12-18')).toBe('18 de dezembro de 2026')
    })
})
