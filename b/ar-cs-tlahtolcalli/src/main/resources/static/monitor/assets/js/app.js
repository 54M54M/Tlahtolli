// Monitor · Navegación entre pestañas, configuración y arranque. Va al final: usa funciones de los demás archivos
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

function loadingHTML() { return `<div class="loading"><span class="spinner"></span>Cargando…</div>`; }
function numVal(id) { return +document.getElementById(id).value || 0; }
function strVal(id) { return document.getElementById(id).value.trim(); }
function selVal(id) { const v = document.getElementById(id).value; return v || null; }

/* TAB ROUTING */
const TAB_TITLES = {
  overview: 'Overview', languages: 'Idiomas', users: 'Usuarios', vocabulary: 'Vocabulario',
  achievements: 'Logros', levels: 'Niveles', units: 'Unidades', lessons: 'Lecciones', exercises: 'Ejercicios',
  lesson_history: 'Historial', user_stats: 'Estadísticas', user_progress: 'Progreso de Usuario',
  user_energy: 'Energía', user_achievements: 'Logros de Usuario', writing_systems: 'Sistemas de Escritura', metrics: 'Métricas', config: 'Configuración',
  credits: 'Créditos', push: 'Recordatorios', words: 'Palabras bloqueadas', reports: 'Reportes', limits: 'Límites', tomin: 'Tomīn', kofi: 'Ko-fi'
};
const TAB_LOADERS = {
  overview: loadOverview, languages: loadLanguages, users: loadUsers, vocabulary: loadVocabulary,
  achievements: loadAchievements, levels: loadLevels, units: loadUnits, lessons: loadLessons, exercises: loadExercises,
  lesson_history: loadHistory, user_stats: loadStats, user_progress: loadUserProgress,
  user_energy: loadUserEnergy, user_achievements: loadUserAchievements, writing_systems: loadWritingSystems, metrics: loadMetrics, config: loadConfig,
  credits: loadCredits, push: loadPush, words: loadWords, reports: loadReports, limits: loadLimits, tomin: loadTomin, kofi: loadKofi
};

function showTab(name) {
  document.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
  const pane = document.getElementById('tab-' + name);
  if (pane) pane.classList.add('active');
  const btn = [...document.querySelectorAll('.nav-btn')].find(b => b.getAttribute('onclick')?.includes(`'${name}'`));
  if (btn) btn.classList.add('active');
  document.getElementById('page-title').textContent = TAB_TITLES[name] || name;
  if (TAB_LOADERS[name]) TAB_LOADERS[name]();
}

/* DROPDOWNS */
function refreshLangDropdowns() {
  const base = '<option value="">— Selecciona —</option>';
  const opts = base + languagesCache.map(l => `<option value="${l.id}">${l.code} · ${l.langName ?? l.lang_name}</option>`).join('');
  ['vocab-lang-id', 'level-lang-id', 'ws-lang-id'].forEach(id => { const el = document.getElementById(id); if (el) el.innerHTML = opts; });
  const userLangEl = document.getElementById('user-lang');
  if (userLangEl) userLangEl.innerHTML = '<option value="">— Sin asignar —</option>' +
          languagesCache.map(l => `<option value="${l.id}">${l.code} · ${l.langName ?? l.lang_name}</option>`).join('');
  const allOpts = '<option value="">Todos los idiomas</option>' +
          languagesCache.map(l => `<option value="${l.id}">${l.code} · ${l.langName ?? l.lang_name}</option>`).join('');
  ['vocab-lang-filter', 'levels-lang-filter', 'ws-lang-filter', 'units-lang-filter'].forEach(id => { const el = document.getElementById(id); if (el) el.innerHTML = allOpts; });
}

async function refreshDropdowns() {
  // Niveles → dropdown de unidades
  try {
    const data = await apiFetch('/levels');
    const rows = data?.content ?? data ?? []; levelsCache = rows;
    const opts = '<option value="">— Selecciona nivel —</option>' +
            rows.map(l => `<option value="${l.id}">${getLangCode(l.languageId ?? l.language_id)} · Lv${l.levelNum ?? l.level_num} · ${l.title}</option>`).join('');
    const el = document.getElementById('unit-level-id'); if (el) el.innerHTML = opts;
  } catch { }

  // Unidades → dropdown de ejercicios + lecciones + filtros de tab
  try {
    const data = await apiFetch('/units');
    unitsCache = data?.content ?? data ?? [];
    const unitOpts = '<option value="">— Selecciona unidad —</option>' +
            unitsCache.map(u => `<option value="${u.id}">${unitLabel(u.id)} · ${u.title}</option>`).join('');
    ['ex-unit-id', 'lesson-unit-id'].forEach(id => { const el = document.getElementById(id); if (el) el.innerHTML = unitOpts; });
    const unitFilterOpts = '<option value="">Todas las unidades</option>' +
            unitsCache.map(u => `<option value="${u.id}">${unitLabel(u.id)} · ${u.title}</option>`).join('');
    ['ex-unit-filter', 'lessons-unit-filter'].forEach(id => { const el = document.getElementById(id); if (el) el.innerHTML = unitFilterOpts; });
  } catch { }

  // Usuarios → filtros de progreso y logros
  try {
    const data = await apiFetch('/users');
    usersCache = data?.content ?? data ?? [];
    const userOpts = usersCache.map(u => `<option value="${u.id}">${u.id} · ${u.username}</option>`).join('');
    const sel = document.getElementById('progress-user-filter');
    if (sel) sel.innerHTML = '<option value="">Todos los usuarios</option>' + userOpts;
    const uaSel = document.getElementById('ua-user-filter');
    if (uaSel) uaSel.innerHTML = '<option value="">— Selecciona usuario —</option>' + userOpts;
  } catch { }
}

async function deleteRecord(entity, id, reloadFn) {
  if (!confirm(`¿Eliminar registro #${id} de ${entity}?`)) return;
  try { await apiFetch(`/${entity}/${id}`, { method: 'DELETE' }); toast('Eliminado ✓'); if (window[reloadFn]) window[reloadFn](); } catch { }
}

/* ══ LOADERS ══ */


function loadConfig() { const saved = localStorage.getItem('tlahtolli_api'); if (saved) document.getElementById('cfg-api').value = saved; }
function saveConfig() {
  API = document.getElementById('cfg-api').value.trim(); localStorage.setItem('tlahtolli_api', API);
  document.getElementById('db-host').textContent = apiHost();
  testConnection();
}
async function testConnection() {
  try {
    await apiFetch('/health');
    document.getElementById('conn-status').textContent = '● Conectado'; document.getElementById('conn-status').style.color = 'var(--jade)';
    document.getElementById('conn-detail').textContent = '→ Conexión exitosa ✓'; toast('Conexión exitosa ✓');
  } catch {
    document.getElementById('conn-status').textContent = '● Error'; document.getElementById('conn-status').style.color = 'var(--coral)';
    document.getElementById('conn-detail').textContent = '→ No se pudo conectar. Verifica que Spring Boot esté corriendo.';
  }
}

window.addEventListener('DOMContentLoaded', async () => {
  const saved = localStorage.getItem('tlahtolli_api'); if (saved) API = saved;
  document.getElementById('db-host').textContent = apiHost();
  await checkHealth();
  // Solo mientras el monitor está a la vista (pestaña oculta o app en segundo plano: no consulta)
  setInterval(() => { if (document.visibilityState === 'visible') checkHealth(); }, HEALTH_EVERY_MS);
  document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible') checkHealth(); });
  startPanel();
});

let panelStarted = false;
async function startPanel() {
  if (panelStarted) { loadOverview(); return; }
  panelStarted = true;
  try { const d = await apiFetch('/languages'); languagesCache = d?.content ?? d ?? []; refreshLangDropdowns(); } catch { }
  await refreshDropdowns();
  loadOverview();
  // Reportes pendientes en el menú (sin bloquear el arranque)
  apiFetch('/admin/reports?status=pending', { quiet: true }).then(r => paintReportsBadge(r?.pending ?? 0)).catch(() => { });
  // Avisos de Ko-fi sin asignar
  apiFetch('/admin/kofi', { quiet: true }).then(r => paintKofiBadge((r || []).filter(k => k.pending).length)).catch(() => { });
}
