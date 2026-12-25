// Ayudantes de la vista Tabla de la semana (views/social/WeeklyTableView.vue). Funciones puras: se prueban en tests/unit.

/**
 * Separador que va después del renglón i: 'up' (termina la zona de primeros puestos), 'down' (empieza la de últimos)
 * o null. top y bottom vienen del back (5 y 3 en un grupo de 13).
 */
export function separatorAfter(i, n, top, bottom) {
    if (top > 0 && top < n && i === top - 1) return 'up'
    if (bottom > 0 && bottom < n && i === n - bottom - 1) return 'down'
    return null
}

/** Nombre que se ve en el renglón: «Tú», «@usuario» o el genérico (alguien con quien hay un bloqueo). */
export function rowName(row, you, generic) {
    if (row.me) return you
    if (row.generic || !row.username) return generic
    return '@' + row.username
}
