import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'

const api = vi.hoisted(() => ({ setLang: vi.fn(() => Promise.resolve({})) }))
vi.mock('@/api/apiClient.js', () => ({ accountApi: api }))

import { i18n, lang, setLang, t } from '@/i18n/index.js'
import { syncAccountLang } from '@/i18n/accountLang.js'
import { backError } from '@/i18n/backErrors.js'

describe('idioma de la app', () => {
    beforeEach(() => { localStorage.clear(); api.setLang.mockClear(); i18n.global.locale.value = 'es' })
    afterEach(() => { i18n.global.locale.value = 'es' })

    it('cambia los textos', () => {
        expect(t('lang.titulo')).toBe('Idioma de la app')
        setLang('en', { reload: false })
        expect(lang()).toBe('en')
        expect(t('lang.titulo')).toBe('App language')
        expect(localStorage.getItem('tl-ui-lang')).toBe('en')
    })

    it('plurales', () => {
        setLang('en', { reload: false })
        expect(t('js.NoticeDot.solicitudes', { n: 1 }, 1)).toBe('1 request')
        expect(t('js.NoticeDot.solicitudes', { n: 3 }, 3)).toBe('3 requests')
    })

    it('errores del back en inglés', () => {
        setLang('en', { reload: false })
        expect(backError('No te alcanzan los tomīn')).toBe('You do not have enough tomīn')
        expect(backError('password: mínimo 8 caracteres')).toBe('password: at least 8 characters')
        expect(backError('Algo que no está')).toBe('Algo que no está')
    })

    it('portugués de Brasil: textos, plurales, errores del back y fechas', async () => {
        setLang('pt', { reload: false })
        expect(lang()).toBe('pt')
        expect(t('lang.titulo')).toBe('Idioma do app')
        expect(t('js.NoticeDot.solicitudes', { n: 3 }, 3)).toBe('3 solicitações')
        expect(backError('No te alcanzan los tomīn')).toBe('Você não tem tomīn suficientes')
        expect(backError('password: mínimo 8 caracteres')).toBe('password: mínimo de 8 caracteres')
        const { dateLocale } = await import('@/i18n/index.js')
        expect(dateLocale()).toBe('pt-BR')
    })

    it('la cuenta en portugués abre la app en portugués', async () => {
        const reload = vi.fn()
        Object.defineProperty(window, 'location', { value: { ...window.location, reload }, writable: true })
        await syncAccountLang({ uiLang: 'pt' })
        expect(lang()).toBe('pt')
    })

    it('al iniciar sesión: lo elegido en el dispositivo se guarda en la cuenta', async () => {
        setLang('en', { reload: false })          // elegido aquí
        await syncAccountLang({ uiLang: 'es' })
        expect(api.setLang).toHaveBeenCalledWith('en')
        expect(lang()).toBe('en')
    })

    it('sin elección en el dispositivo se usa la de la cuenta', async () => {
        const reload = vi.fn()
        Object.defineProperty(window, 'location', { value: { ...window.location, reload }, writable: true })
        await syncAccountLang({ uiLang: 'en' })
        expect(lang()).toBe('en')
        expect(api.setLang).not.toHaveBeenCalled()
        expect(reload).toHaveBeenCalled()
    })
})
