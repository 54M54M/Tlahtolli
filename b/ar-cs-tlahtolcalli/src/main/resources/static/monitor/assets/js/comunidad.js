// Monitor · Créditos, suspender, reportes, palabras bloqueadas y recordatorios
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

/* ── CRÉDITOS (ct_credits) ── */
let creditsCache = [];
async function loadCredits() {
  const body = document.getElementById('credits-body'); body.innerHTML = loadingHTML();
  try {
    if (!languagesCache.length) await loadLanguages();
    const rows = await apiFetch('/admin/credits') ?? []; creditsCache = rows;
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="credits-table">
        <thead><tr><th>Idioma</th><th>Cómo aparece</th><th>En qué ayudó</th><th>Variante</th><th>Enlaces</th><th>Orden</th><th>Aceptó</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td><span class="chip chip-green">${esc(r.code)}</span></td>
          <td><div class="u-cell">${avatarHTML(r.displayName)}<div><strong>${esc(r.displayName)}</strong>${r.username ? `<div style="font-size:.7rem;color:var(--muted)">@${esc(r.username)}</div>` : ''}</div></div></td>
          <td style="font-size:.78rem;max-width:320px">${esc(r.role)}</td>
          <td style="color:var(--muted);font-size:.78rem">${esc(r.variant ?? '—')}</td>
          <td style="font-size:.75rem">${(r.links || []).map(l => `<a href="${esc(l.url)}" target="_blank" rel="noopener" style="color:var(--jade);margin-right:8px">${esc(l.label)} ↗</a>`).join('') || '<span style="color:var(--muted)">—</span>'}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${r.sortOrder ?? 0}</td>
          <td>${r.consent ? '<span class="chip chip-green">Sí</span>' : '<span class="chip chip-amber">Oculto</span>'}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick="editCredit(${r.id})">Editar</button>
            <button class="btn btn-danger btn-sm" onclick="deleteCredit(${r.id})">Eliminar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function creditLinkRow(l = {}) {
  const row = document.createElement('div');
  row.className = 'credit-link';
  row.style.cssText = 'display:grid;grid-template-columns:120px 1fr auto;gap:6px';
  row.innerHTML = `<input type="text" class="cl-label" placeholder="Instagram" maxlength="40" value="${esc(l.label ?? '')}" />
    <input type="text" inputmode="url" class="cl-url" placeholder="https://…" maxlength="300" value="${esc(l.url ?? '')}" />
    <button type="button" class="btn btn-danger btn-sm" onclick="this.parentElement.remove()">✕</button>`;
  return row;
}
function addCreditLink(l) { document.getElementById('credit-links').appendChild(creditLinkRow(l)); }
function fillCreditLangs() {
  const sel = document.getElementById('credit-lang');
  sel.innerHTML = '<option value="">— Selecciona —</option>' + languagesCache.map(l =>
    `<option value="${l.id}">${esc(l.code)} · ${esc(l.langName ?? l.lang_name ?? '')}</option>`).join('');
}
function openModalCredit() {
  resetModal('modal-credit'); fillCreditLangs();
  document.getElementById('credit-links').innerHTML = ''; addCreditLink();
  document.getElementById('credit-consent').checked = false;
  openModal('modal-credit');
}
function editCredit(id) {
  const r = creditsCache.find(c => c.id === id); if (!r) return;
  resetModal('modal-credit'); fillCreditLangs();
  document.getElementById('credit-id').value = r.id;
  document.getElementById('credit-lang').value = r.languageId;
  document.getElementById('credit-name').value = r.displayName ?? '';
  document.getElementById('credit-role').value = r.role ?? '';
  document.getElementById('credit-variant').value = r.variant ?? '';
  document.getElementById('credit-username').value = r.username ?? '';
  document.getElementById('credit-sort').value = r.sortOrder ?? 0;
  document.getElementById('credit-consent').checked = !!r.consent;
  const box = document.getElementById('credit-links'); box.innerHTML = '';
  (r.links?.length ? r.links : [{}]).forEach(addCreditLink);
  document.getElementById('modal-credit-title').textContent = 'Editar crédito'; openModal('modal-credit');
}
async function saveCredit() {
  const id = strVal('credit-id');
  const links = [...document.querySelectorAll('#credit-links .credit-link')]
    .map(r => ({ label: r.querySelector('.cl-label').value.trim(), url: r.querySelector('.cl-url').value.trim() }))
    .filter(l => l.url);
  const payload = {
    languageId: selVal('credit-lang') ? +selVal('credit-lang') : null, displayName: strVal('credit-name'),
    role: strVal('credit-role'), variant: strVal('credit-variant') || null, links,
    sortOrder: numVal('credit-sort'), consent: document.getElementById('credit-consent').checked,
    username: strVal('credit-username') || null
  };
  try {
    if (id) await apiFetch('/admin/credits/' + id, { method: 'PUT', body: JSON.stringify(payload) });
    else await apiFetch('/admin/credits', { method: 'POST', body: JSON.stringify(payload) });
    toast(id ? 'Crédito actualizado ✓' : 'Crédito creado ✓'); closeModal('modal-credit'); resetModal('modal-credit'); loadCredits();
  } catch { }
}
async function deleteCredit(id) {
  const r = creditsCache.find(c => c.id === id);
  if (!confirm(`¿Eliminar el crédito de "${r?.displayName ?? id}"?\n\nDeja de aparecer en /creditos.`)) return;
  try { await apiFetch('/admin/credits/' + id, { method: 'DELETE' }); toast('Crédito eliminado ✓'); loadCredits(); } catch { }
}

/* ── SUSPENDER (desde Acceso o Reportes) ── */
function paintSuspend(on, since) {
  document.getElementById('access-suspend-text').innerHTML = on
    ? `<span class="chip chip-red">Suspendida</span> desde ${fmtDate(since)} · no puede entrar y no aparece en la app`
    : '<span class="chip chip-green">Activa</span>';
  const b = document.getElementById('access-suspend-btn');
  b.textContent = on ? 'Reactivar' : 'Suspender';
  b.className = 'btn btn-sm ' + (on ? 'btn-ghost' : 'btn-danger');
  b.dataset.on = on ? '1' : '';
}
async function setSuspended(id, on, name) {
  if (on && !confirm(`¿Suspender a @${name}?\n\nSe cierran sus sesiones, no podrá iniciar sesión y deja de aparecer en perfiles, listas y búsquedas.`)) return false;
  if (!on && !confirm(`¿Reactivar a @${name}?`)) return false;
  try {
    await apiFetch(`/admin/users/${id}/suspend`, { method: 'POST', body: JSON.stringify({ suspended: on }) });
    toast(on ? 'Cuenta suspendida ✓' : 'Cuenta reactivada ✓');
    return true;
  } catch { return false; }
}
async function toggleSuspend() {
  const id = strVal('access-user-id');
  const on = !document.getElementById('access-suspend-btn').dataset.on;
  if (await setSuspended(id, on, strVal('access-username'))) paintSuspend(on, new Date().toISOString());
}

/* ── REPORTES (ta_reports) ── */
let reportsCache = [];
async function loadReports() {
  const body = document.getElementById('reports-body'); body.innerHTML = loadingHTML();
  try {
    const r = await apiFetch(`/admin/reports?status=${strVal('reports-status') || 'pending'}&kind=${strVal('reports-kind') || 'all'}`);
    paintReportsBadge(r?.pending ?? 0);
    const rows = reportsCache = r?.items ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="reports-table">
        <thead><tr><th>Fecha</th><th>Tipo</th><th>Qué se reportó</th><th>Motivos y comentario</th><th>Reporta</th><th>Estado</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(x => {
          let d = {}; try { d = JSON.parse(x.details || '{}'); } catch { }
          const target = x.kind === 'profile'
            ? (x.reported
                ? `<strong>@${esc(x.reported)}</strong> ${x.reported_suspended_at ? '<span class="chip chip-red">suspendida</span>' : ''}
                   <div style="font-size:.7rem;color:var(--muted)">${x.reported_total} reporte${x.reported_total == 1 ? '' : 's'} en total</div>`
                : '<span style="color:var(--muted)">cuenta borrada</span>')
            : `<span style="font-size:.78rem">${esc(d['Idioma'] ?? '')} · ${esc(d['Ejercicio'] ?? '')}</span>
               <div style="font-size:.7rem;color:var(--muted);max-width:260px">${esc(d['Frase'] ?? d['Instrucción'] ?? '')}</div>`;
          const actions = [];
          if (x.kind === 'profile' && x.reported_id) {
            actions.push(`<button class="btn btn-ghost btn-sm" onclick="openAccess(${x.reported_id})">Acceso</button>`);
            actions.push(x.reported_suspended_at
              ? `<button class="btn btn-ghost btn-sm" onclick="suspendFromReport(${x.reported_id}, false, '${esc(x.reported)}')">Reactivar</button>`
              : `<button class="btn btn-danger btn-sm" onclick="suspendFromReport(${x.reported_id}, true, '${esc(x.reported)}')">Suspender</button>`);
          }
          actions.push(x.status === 'pending'
            ? `<button class="btn btn-primary btn-sm" onclick="setReportStatus(${x.id}, 'resolved')">Resolver</button>`
            : `<button class="btn btn-ghost btn-sm" onclick="setReportStatus(${x.id}, 'pending')">Reabrir</button>`);
          return `<tr>
            <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted);white-space:nowrap">${fmtDate(x.created_at)}</td>
            <td>${x.kind === 'profile' ? '<span class="chip chip-amber">perfil</span>' : '<span class="chip chip-blue">ejercicio</span>'}</td>
            <td>${target}</td>
            <td style="font-size:.78rem;max-width:320px"><strong>${esc(x.reasons || '—')}</strong>${x.comment ? `<div style="color:var(--muted);white-space:pre-wrap">${esc(x.comment)}</div>` : ''}</td>
            <td style="font-size:.78rem">${x.reporter ? '@' + esc(x.reporter) : '<span style="color:var(--muted)">—</span>'}</td>
            <td>${x.status === 'pending' ? '<span class="chip chip-red">pendiente</span>' : '<span class="chip chip-green">resuelto</span>'}</td>
            <td><div style="display:flex;gap:6px;flex-wrap:wrap">${actions.join('')}</div></td></tr>`;
        }).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
function paintReportsBadge(n) {
  const b = document.getElementById('reports-badge'); if (!b) return;
  b.textContent = n; b.style.display = n ? 'inline-block' : 'none';
}
async function setReportStatus(id, status) {
  try { await apiFetch('/admin/reports/' + id, { method: 'PUT', body: JSON.stringify({ status }) }); toast(status === 'resolved' ? 'Reporte resuelto ✓' : 'Reporte reabierto ✓'); loadReports(); } catch { }
}
async function suspendFromReport(userId, on, name) {
  if (await setSuspended(userId, on, name)) loadReports();
}


/* ── PALABRAS BLOQUEADAS (ct_blocked_words) ── */
async function loadWords() {
  const body = document.getElementById('words-body'); body.innerHTML = loadingHTML();
  try {
    const [rows, matches] = await Promise.all([apiFetch('/admin/blocked-words'), apiFetch('/admin/blocked-words/matches')]);
    document.getElementById('words-matches').innerHTML = (matches ?? []).length
      ? `<p style="font-size:.78rem;color:var(--amber);margin:10px 0">Usuarios que ya existen y no pasarían el filtro: ${matches.map(m =>
          `<a href="#" onclick="openAccess(${m.id});return false" style="color:var(--jade)">@${esc(m.username)}</a>`).join(', ')} · cámbialos en Usuarios → Acceso</p>`
      : '';
    if (!rows?.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="words-table">
        <thead><tr><th>Palabra</th><th>Tipo</th><th>Alta</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td><strong>${esc(r.word)}</strong></td>
          <td>${r.match === 'contains' ? '<span class="chip chip-red">contiene</span>' : '<span class="chip chip-blue">exacta</span>'}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${fmtDate(r.created_at ?? r.createdAt)}</td>
          <td><button class="btn btn-danger btn-sm" onclick="deleteWord(${r.id},'${esc(r.word)}')">Quitar</button></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
async function addWord() {
  const word = strVal('word-new'); if (!word) return;
  try {
    await apiFetch('/admin/blocked-words', { method: 'POST', body: JSON.stringify({ word, match: strVal('word-match') }) });
    document.getElementById('word-new').value = ''; toast('Palabra agregada ✓'); loadWords();
  } catch { }
}
async function deleteWord(id, word) {
  if (!confirm(`¿Quitar "${word}"?\n\nSe podrá volver a usar en nombres de usuario.`)) return;
  try { await apiFetch('/admin/blocked-words/' + id, { method: 'DELETE' }); toast('Palabra quitada ✓'); loadWords(); } catch { }
}

/* ── RECORDATORIOS (ta_push_subs) ── */
async function loadPush() {
  const body = document.getElementById('push-body'); body.innerHTML = loadingHTML();
  try {
    if (!usersCache.length) { try { usersCache = (await apiFetch('/users'))?.content ?? []; } catch { } }
    const r = await apiFetch('/admin/push');
    document.getElementById('push-status').innerHTML = r.enabled
      ? '<span class="chip chip-green">Activo</span> 9:00 · 15:00 · 20:00 (hora del dispositivo), mientras no haya estudiado'
      : '<span class="chip chip-red">Sin llaves VAPID</span> los avisos no salen';
    const rows = r.devices ?? [];
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    const mono = "font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)";
    body.innerHTML = `<table id="push-table">
        <thead><tr><th>ID</th><th>Usuario</th><th>Navegador</th><th>Zona horaria</th><th>Último aviso</th><th>Alta</th><th>Acciones</th></tr></thead>
        <tbody>${rows.map(d => `<tr>
          <td style="${mono}">${d.id}</td>
          <td>${userCell(d.userId)}</td>
          <td><span class="chip chip-blue">${esc(d.service)}</span></td>
          <td style="${mono}">${esc(d.timeZone)}</td>
          <td style="${mono}">${d.lastSentAt ? new Date(d.lastSentAt).toLocaleString('es-MX', { dateStyle: 'short', timeStyle: 'short' }) : '—'}</td>
          <td style="${mono}">${fmtDate(d.createdAt)}</td>
          <td><div style="display:flex;gap:6px">
            <button class="btn btn-ghost btn-sm" onclick="testPush(${d.id})">Probar</button>
            <button class="btn btn-danger btn-sm" onclick="deletePush(${d.id})">Quitar</button>
          </div></td></tr>`).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}
async function testPush(id) {
  try {
    const r = await apiFetch(`/admin/push/${id}/test`, { method: 'POST' });
    if (r.sent) toast('Aviso enviado ✓');
    else if (r.result === 'GONE') { toast('Ese dispositivo ya no existe; se quitó', true); loadPush(); }
    else toast('No se pudo enviar (' + r.result + ')', true);
  } catch { }
}
async function deletePush(id) {
  if (!confirm('¿Quitar este dispositivo?\n\nDeja de recibir recordatorios hasta que el usuario los vuelva a activar.')) return;
  try { await apiFetch('/admin/push/' + id, { method: 'DELETE' }); toast('Dispositivo quitado ✓'); loadPush(); } catch { }
}
