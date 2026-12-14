// Monitor · Estado, utilidades, conexión con la API, sesión de administrador, avisos y ventanas
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

let API = localStorage.getItem('tlahtolli_api') || `${window.location.origin}/api`;
let languagesCache = [];
let unitsCache = [];
let usersCache = [];
let levelsCache = [];
const HEALTH_EVERY_MS = 60000;

// Avatares Blobatar (mismo generador que la app). Si el CDN falla, se muestran iniciales.
let blobatarUri = null;
import('https://cdn.jsdelivr.net/npm/blobatar@2.7.0/dist/uri.js')
        .then(m => { blobatarUri = m.blobatarUri; if (document.getElementById('users-table')) loadUsers(); })
        .catch(() => { });
function avatarHTML(username) {
  const name = username || 'tlahtolcalli';
  if (blobatarUri) { try { return `<img class="u-av" src="${blobatarUri(name)}" alt="">`; } catch { } }
  return `<span class="u-av">${esc(name.slice(0, 2).toUpperCase())}</span>`;
}
function esc(v) { return String(v ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])); }
function userName(id) { const u = usersCache.find(x => x.id === id || x.id === +id); return u ? u.username : `#${id ?? '?'}`; }
function userCell(id) { const n = userName(id); return `<div class="u-cell">${avatarHTML(n.startsWith('#') ? null : n)}<span>${esc(n)}</span></div>`; }
function levelOf(id) { return levelsCache.find(l => l.id === id || l.id === +id); }
function unitOf(id) { return unitsCache.find(u => u.id === id || u.id === +id); }
function unitLabel(id) {
  const u = unitOf(id); if (!u) return id ?? '—';
  const lv = levelOf(u.levelId ?? u.level_id);
  const lang = lv ? getLangCode(lv.languageId ?? lv.language_id) : '?';
  return `${lang} · L${lv ? (lv.levelNum ?? lv.level_num) : '?'} · U${u.unitNum ?? u.unit_num}`;
}
function unitLangId(u) { const lv = levelOf(u.levelId ?? u.level_id); return lv ? (lv.languageId ?? lv.language_id) : null; }
function apiHost() { try { return new URL(API).host; } catch { return API; } }

/* ══ ESTADO DEL SERVICIO (GET /api/health) ══ */
async function checkHealth(manual = false) {
  const pill = document.getElementById('svc-pill'), txt = document.getElementById('svc-pill-text');
  const set = (id, v) => { const el = document.getElementById(id); if (el) el.textContent = v; };
  set('svc-endpoint', API + '/health');
  const t0 = performance.now();
  // Render free duerme tras 15 min: si tarda más de 3 s, se está despertando
  const slow = setTimeout(() => { pill.className = 'svc-pill waking'; txt.textContent = 'Despertando…'; }, 3000);
  try {
    const ctrl = new AbortController(); const to = setTimeout(() => ctrl.abort(), 60000);
    const res = await fetch(API + '/health', { signal: ctrl.signal, cache: 'no-store' });
    clearTimeout(to);
    const ms = Math.round(performance.now() - t0);
    if (!res.ok) throw new Error('HTTP ' + res.status);
    const d = await res.json().catch(() => ({}));
    const up = String(d.status ?? 'UP').toUpperCase() === 'UP';
    pill.className = 'svc-pill ' + (up ? 'up' : 'down');
    txt.textContent = `${up ? 'UP' : (d.status ?? 'DOWN')} · ${ms} ms`;
    set('svc-status', d.status ?? 'UP'); set('svc-latency', ms + ' ms');
    set('svc-time', d.timestamp ? fmtDate(d.timestamp) : '—');
    setConn(true);
    if (manual) toast(`Backend ${up ? 'activo' : 'con problemas'} · ${ms} ms`, !up);
  } catch (e) {
    pill.className = 'svc-pill down'; txt.textContent = 'DOWN';
    set('svc-status', 'Sin respuesta (' + (e.name === 'AbortError' ? 'timeout' : e.message) + ')');
    set('svc-latency', '—'); set('svc-time', '—');
    setConn(false);
    if (manual) toast('El backend no responde', true);
  } finally {
    clearTimeout(slow);
    set('svc-checked', new Date().toLocaleTimeString('es-MX'));
  }
}
function setConn(ok) {
  const el = document.getElementById('conn-status'); if (!el) return;
  el.textContent = ok ? '● Conectado' : '● Desconectado'; el.style.color = ok ? 'var(--jade)' : 'var(--coral)';
}

/* ══ CONTENIDO POR IDIOMA (calculado en el cliente) ══ */
async function loadContentByLanguage() {
  const body = document.getElementById('content-lang-body'); body.innerHTML = loadingHTML();
  try {
    const [langs, levels, units, vocab, exercises, lessons] = await Promise.all([
      apiFetch('/languages'), apiFetch('/levels'), apiFetch('/units'),
      apiFetch('/vocabulary'), apiFetch('/exercises'), apiFetch('/lessons').catch(() => [])
    ]);
    const L = langs?.content ?? langs ?? [], LV = levels?.content ?? levels ?? [], U = units?.content ?? units ?? [];
    const V = vocab?.content ?? vocab ?? [], E = exercises?.content ?? exercises ?? [], LS = lessons?.content ?? lessons ?? [];
    languagesCache = L; levelsCache = LV; unitsCache = U;
    if (!L.length) { body.innerHTML = emptyHTML(); return; }
    const langOfUnit = {}; U.forEach(u => langOfUnit[u.id] = unitLangId(u));
    const users = usersCache.length ? usersCache : [];
    const rows = L.map(l => {
      const lv = LV.filter(x => (x.languageId ?? x.language_id) === l.id);
      const un = U.filter(u => langOfUnit[u.id] === l.id);
      const ex = E.filter(e => langOfUnit[e.unitId ?? e.unit_id] === l.id);
      const ls = LS.filter(x => langOfUnit[x.unitId ?? x.unit_id] === l.id);
      const vo = V.filter(v => (v.languageId ?? v.language_id) === l.id);
      const learners = users.filter(u => (u.currentLang ?? u.current_lang) === l.id).length;
      const freeLv = lv.filter(x => x.isFree ?? x.is_free).length;
      return { l, lv: lv.length, freeLv, un: un.length, ls: ls.length, ex: ex.length, vo: vo.length, learners };
    });
    const n = v => `<td style="font-family:'IBM Plex Mono',monospace">${v}</td>`;
    body.innerHTML = `<table id="content-lang-table">
        <thead><tr><th>Idioma</th><th>Niveles</th><th>Unidades</th><th>Lecciones</th><th>Ejercicios</th><th>Vocabulario</th><th>Usuarios activos</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td><span class="chip chip-green">${esc(r.l.code)}</span> <strong>${esc(r.l.langName ?? r.l.lang_name)}</strong></td>
          ${n(`${r.lv}${r.freeLv && r.freeLv !== r.lv ? ` <span style="color:var(--muted)">(${r.freeLv} gratis)</span>` : ''}`)}
          ${n(r.un)}${n(r.ls)}${n(r.ex)}${n(r.vo)}${n(r.learners)}
        </tr>`).join('')}</tbody></table>
        <p style="padding:10px 18px;font-size:.7rem;color:var(--muted)">Usuarios activos = usuarios cuyo idioma actual es ese idioma.</p>`;
  } catch { body.innerHTML = errorHTML(); }
}

// ── sesión de administrador ──
// El servidor solo entrega esta página a una sesión con rol admin (ver SecurityConfig) y
// escribe aquí un token de 60 min para llamar a la API. Si vence, se vuelve al login.
const ADMIN_TOKEN = document.querySelector('meta[name="api-token"]')?.content || '';
function getToken() { return ADMIN_TOKEN; }
function sessionExpired() { window.location.href = '/monitor/login?expired'; }

async function apiFetch(path, opts = {}) {
  try {
    const token = getToken();
    const res = await fetch(API + path, { ...opts, headers: { 'Content-Type': 'application/json', 'X-Tlahtolcalli-Env': 'monitor', ...(token ? { Authorization: 'Bearer ' + token } : {}), ...opts.headers } });
    if (res.status === 401) { sessionExpired(); throw new Error('HTTP 401'); }
    if (!res.ok) {
      let msg = `HTTP ${res.status}`;
      try { const j = await res.json(); msg = j?.error && j.error !== 'Bad Request' ? j.error : (j?.message || msg); } catch { }
      throw new Error(msg);
    }
    return res.status === 204 ? null : res.json();
  } catch (e) { if (!opts.quiet) toast('Error: ' + e.message, true); throw e; }
}

function toast(msg, isError = false) {
  const t = document.getElementById('toast');
  t.textContent = msg;
  t.style.background = isError ? 'var(--coral)' : 'var(--jade)';
  t.classList.add('show');
  setTimeout(() => t.classList.remove('show'), 2800);
}

function openModal(id) { document.getElementById(id).classList.add('open'); }
function closeModal(id) { document.getElementById(id).classList.remove('open'); }
document.querySelectorAll('.modal-overlay').forEach(o => {
  o.addEventListener('click', e => { if (e.target === o) o.classList.remove('open'); });
});
function resetModal(id) {
  const modal = document.getElementById(id);
  modal.querySelectorAll('input:not([type=hidden]),textarea').forEach(el => el.value = '');
  modal.querySelectorAll('input[type=hidden]').forEach(el => el.value = '');
  const defaults = {
    'modal-language': 'Nuevo idioma', 'modal-user': 'Nuevo usuario', 'modal-vocab': 'Nueva palabra',
    'modal-achievement': 'Nuevo logro', 'modal-level': 'Nuevo nivel', 'modal-unit': 'Nueva unidad',
    'modal-lesson': 'Nueva lección', 'modal-exercise': 'Nuevo ejercicio', 'modal-writing-system': 'Nuevo Sistema de Escritura',
    'modal-credit': 'Nuevo crédito'
  };
  const titleEl = modal.querySelector('.modal-title');
  if (titleEl && defaults[id]) titleEl.textContent = defaults[id];
}

function filterTable(tableId, query) {
  const tbl = document.getElementById(tableId);
  if (!tbl) return;
  const q = query.toLowerCase();
  tbl.querySelectorAll('tbody tr').forEach(tr => { tr.style.display = tr.textContent.toLowerCase().includes(q) ? '' : 'none'; });
}

function getLangCode(id) { const l = languagesCache.find(x => x.id === id || x.id === +id); return l ? l.code : (id ?? '?'); }
function pct(v) { if (!v && v !== 0) return 'chip-red'; if (v >= .8) return 'chip-green'; if (v >= .5) return 'chip-amber'; return 'chip-red'; }
function diffChip(d) { if (d === 'easy') return 'chip-green'; if (d === 'medium') return 'chip-amber'; if (d === 'hard') return 'chip-red'; return 'chip-blue'; }
function fmtDate(d) { if (!d) return '—'; try { return new Date(d).toLocaleDateString('es-MX', { day: '2-digit', month: 'short', year: '2-digit' }); } catch { return d; } }
function emptyHTML() { return `<div class="empty"><p>Sin registros aún</p></div>`; }
function errorHTML() { return `<div class="empty"><p style="color:var(--coral)">No se pudo conectar con la API.<br><small>Verifica que Spring Boot esté corriendo.</small></p></div>`; }
/* ══ MÉTRICAS (GET /api/admin/metrics) ══ */
let metricsTimer = null;
const mono = v => `<td style="font-family:'IBM Plex Mono',monospace">${v ?? '—'}</td>`;
const kv = rows => `<div class="svc-grid">${rows.map(([k, v]) => `<div><p class="k">${k}</p><p class="v">${v ?? '—'}</p></div>`).join('')}</div>`;
const offHTML = src => src?.configured === false
        ? `<div class="empty"><p style="color:var(--muted)">${esc(src.error)}<br><small>Agrega las variables de entorno en Render para activarlo.</small></p></div>`
        : `<div class="empty"><p style="color:var(--coral)">No respondió: ${esc(src?.error ?? 'error')}</p></div>`;
const dur = s => { s = Number(s) || 0; const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60); return (d ? d + 'd ' : '') + (h ? h + 'h ' : '') + m + 'm'; };
const when = d => { if (!d) return '—'; try { return new Date(typeof d === 'number' ? d * 1000 : d).toLocaleString('es-MX', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }); } catch { return d; } };
const stateChip = st => { const s = String(st || '').toLowerCase();
  const c = ['ready', 'live', 'up', 'succeeded'].includes(s) ? 'chip-green' : ['error', 'failed', 'build_failed', 'update_failed', 'down', 'canceled'].includes(s) ? 'chip-red' : 'chip-amber';
  return `<span class="chip ${c}">${esc(st || '—')}</span>`; };
const card = (label, value, sub, accent) => `<div class="stat-card" style="--accent:${accent}"><p class="label">${label}</p><p class="value">${value ?? '—'}</p><p class="sub">${sub ?? ''}</p></div>`;
const bar = pctv => { const p = Math.max(0, Math.min(100, Number(pctv) || 0)); const col = p > 85 ? 'var(--coral)' : p > 60 ? 'var(--amber)' : 'var(--jade)';
  return `<div class="ebar"><div class="ebar-track"><div class="ebar-fill" style="width:${p}%;background:${col}"></div></div><span style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${p.toFixed(0)}%</span></div>`; };
