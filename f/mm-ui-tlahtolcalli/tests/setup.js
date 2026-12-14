// Componentes con $t: el idioma (español por defecto) se instala en cada montaje
import { config } from '@vue/test-utils'
import { i18n } from '@/i18n/index.js'

config.global.plugins.push(i18n)
