// Monitor · Consumo de Neon y resumen
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

// ── Consumo de Neon: CU-h del mes, ritmo y cuándo se acabaría (GET /api/admin/neon-usage) ──
// Plan gratis: 100 CU-h; al llegar, la base se apaga hasta el siguiente periodo. Aviso desde 70 %.
async function loadNeonUsage(refresh = false) {
  const body = document.getElementById('neon-body');
  if (!body) return;
  const fmt = d => d ? new Date(d).toLocaleString('es-MX', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' }) : '—';
  const kv = (k, v, color) => `<div><p class="k">${k}</p><p class="v"${color ? ` style="color:${color}"` : ''}>${v}</p></div>`;
  try {
    const u = await apiFetch('/admin/neon-usage' + (refresh ? '?refresh=true' : ''));
    if (!u?.configured) {
      body.innerHTML = `<p style="color:var(--muted);font-size:.85rem">Sin configurar. En Render agrega <code>NEON_API_KEY</code>
        (Neon → Account settings → API keys) y <code>NEON_PROJECT_ID</code> (Neon → Settings → General).</p>`;
      return;
    }
    if (u.error) { body.innerHTML = `<p style="color:var(--coral);font-size:.85rem">${u.error}</p>`; return; }
    document.getElementById('neon-project').textContent = u.project ? '· ' + u.project : '';
    const pct = Math.min(100, u.percent ?? 0);
    const color = pct >= 90 ? 'var(--coral)' : pct >= 70 ? 'var(--amber)' : 'var(--jade)';
    const exhaust = u.exhaustAt
      ? `<p style="margin-top:.75rem;color:${color};font-size:.85rem">⚠ A este ritmo se acaba el <b>${fmt(u.exhaustAt)}</b>: la base se apagaría hasta el ${fmt(u.resetAt)}</p>`
      : (u.projected != null ? `<p style="margin-top:.75rem;color:var(--muted);font-size:.85rem">A este ritmo alcanza hasta el reinicio (~${u.projected} CU-h al cierre).</p>` : '');
    body.innerHTML = `
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:.4rem">
        <span style="font-size:1.5rem;font-weight:700;color:${color}">${u.cuHours} <span style="font-size:.85rem;color:var(--muted)">/ ${u.limitHours} CU-h</span></span>
        <span style="font-family:'IBM Plex Mono',monospace;color:${color}">${u.percent}%</span>
      </div>
      <div style="height:8px;background:var(--border);border-radius:4px;overflow:hidden">
        <div style="height:100%;width:${pct}%;background:${color}"></div>
      </div>
      ${exhaust}
      <div class="svc-grid" style="margin-top:.75rem">
        ${kv('Ritmo', u.perDay != null ? `${u.perDay} CU-h/día` : '—')}
        ${kv('Horas encendida', u.activeHours != null ? `${u.activeHours} h` : '—')}
        ${kv('Última actividad', fmt(u.lastActiveAt))}
        ${kv('Se reinicia', fmt(u.resetAt))}
      </div>`;
    // Aviso también en la pestaña: el monitor se abre poco, que se note
    if (pct >= 70) toast(`Neon: ${u.percent}% de las CU-h del mes`);
  } catch {
    body.innerHTML = `<p style="color:var(--muted);font-size:.85rem">No se pudo leer el consumo.</p>`;
  }
}

// ── Ambiente: local, dev o prod, y a qué base, back y front está conectado (GET /api/admin/environment) ──
const ENV_CHIP = { local: 'chip-amber', dev: 'chip-blue', prod: 'chip-green' };
async function loadEnvironment() {
  const body = document.getElementById('env-body');
  try {
    const e = await apiFetch('/admin/environment', { quiet: true });
    ['env-chip', 'env-card-chip'].forEach(id => {
      const chip = document.getElementById(id);
      chip.className = 'chip env-chip ' + (ENV_CHIP[e.env] || 'chip-purple');
      chip.textContent = String(e.env || '?').toUpperCase();
      chip.hidden = false;
    });
    document.body.classList.toggle('env-noprod', e.env !== 'prod');
    const col = (k, x) => `<div><p class="k">${k}</p><p class="v">${esc(x?.label ?? '—')}</p><p class="env-sub">${esc(x?.detail ?? '')}</p></div>`;
    body.innerHTML = `<div class="svc-grid">${col('Base de datos', e.db)}${col('Back', e.back)}${col('Front', e.front)}</div>`
      + (e.warning ? `<p class="env-warn">⚠ ${esc(e.warning)}</p>` : '');
  } catch {
    body.innerHTML = `<p style="color:var(--muted);font-size:.85rem;padding:1rem 1.25rem">No se pudo leer el ambiente.</p>`;
  }
}

// ── Base de datos de prod: Principal / Respaldo (DatabaseSwitchService) ──────────────────────────────
let dbState = null;
let dbPoll = null;

async function loadDatabase() {
  const body = document.getElementById('db-body');
  const btn = document.getElementById('db-switch-btn');
  try {
    const d = await apiFetch('/admin/database', { quiet: true });
    dbState = d;
    if (!d.configured) {
      btn.hidden = true;
      body.innerHTML = `<p class="env-warn" style="padding:14px 18px">Faltan variables en Render: ${esc((d.missing || []).join(', '))}</p>`;
      return;
    }
    const active = d.bases.find(b => b.key === d.active);
    const other = d.bases.find(b => b.key !== d.active) || d.bases[1];
    const switching = !!d.switching;   // cambio automático: copiando datos, escrituras en pausa
    const restarting = !switching && d.deploy && d.deploy.finished === false;
    const cu = b => b.cuHours != null ? `Consumo del mes: ${b.cuHours} / ${b.limitHours} CU-h` : '';
    const elapsed = s => { const t = Math.max(0, Math.round((Date.now() - new Date(s)) / 1000)); return `${Math.floor(t / 60)} min ${t % 60} s`; };
    const label = k => (d.bases.find(b => b.key === k) || {}).label || k;
    const chip = switching ? '<span class="chip chip-amber" style="margin-left:6px">CAMBIANDO</span>'
      : restarting ? '<span class="chip chip-amber" style="margin-left:6px">REINICIANDO</span>'
      : '<span class="chip chip-green" style="margin-left:6px">ACTIVA</span>';
    const usedSub = switching ? `Copiando datos a ${other.label}… la app guarda en el teléfono mientras tanto`
      : restarting ? `Deploy en Render: en curso (${elapsed(d.deploy.startedAt)})` : cu(active || {});
    const sw = d.lastSwitch;
    const bk = d.lastBackup;
    const fmtWhen = at => new Date(at).toLocaleString('es-MX', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' });
    const swAt = sw ? fmtWhen(sw.at) : '—';
    body.innerHTML = `<div class="svc-grid">
        <div><p class="k">En uso</p><p class="v">${active ? esc(active.label) + chip : '—'}</p>
          <p class="env-sub">${esc(active ? active.detail : 'DB_URL no es ninguna de las dos bases')}</p><p class="env-sub">${esc(usedSub)}</p></div>
        <div><p class="k">Otra base</p><p class="v">${esc(other.label)}</p><p class="env-sub">${esc(other.detail)}</p><p class="env-sub">${esc(cu(other))}</p></div>
        ${switching
          ? `<div><p class="k">Último cambio</p><p class="v">En curso</p><p class="env-sub">${esc(d.switching.reason || '')}</p></div>`
          : `<div><p class="k">Último cambio</p><p class="v">${esc(swAt)}</p><p class="env-sub">${sw ? esc(label(sw.from) + ' → ' + label(sw.to)) : 'nunca'}</p></div>`}
      </div>
      <div class="svc-grid" style="border-top:1px solid var(--border)">
        <div><p class="k">Cambio automático</p><p class="v">Al ${esc(d.auto?.threshold ?? 95)}%</p>
          <p class="env-sub">Revisa cada hora · la otra base debe ir abajo del ${esc(d.auto?.otherMax ?? 5)}%</p></div>
        <div><p class="k">Último respaldo</p><p class="v">${esc(bk ? fmtWhen(bk.at) : '—')}</p>
          <p class="env-sub">${bk ? esc(label(bk.from) + ' → ' + label(bk.to) + (bk.tables != null ? ` · ${bk.tables} tablas, ${Number(bk.rows).toLocaleString('es-MX')} filas` : '')) : 'todavía no corre'}</p></div>
        <div></div>
      </div>`;
    btn.textContent = 'Cambiar a ' + other.label;
    btn.hidden = false;
    btn.disabled = restarting || switching;
    btn.style.opacity = restarting || switching ? '.5' : '';
    // Mientras copia o Render despliega, la tarjeta se actualiza sola
    clearTimeout(dbPoll);
    if (restarting || switching) dbPoll = setTimeout(loadDatabase, 15000);
  } catch {
    btn.hidden = true;
    body.innerHTML = `<p style="color:var(--muted);font-size:.85rem;padding:1rem 1.25rem">No se pudo leer la base de datos de prod.</p>`;
  }
}

function openDbSwitch() {
  if (!dbState?.configured) return;
  const active = dbState.bases.find(b => b.key === dbState.active);
  const other = dbState.bases.find(b => b.key !== dbState.active) || dbState.bases[1];
  const endpoint = String(other.detail || '').split(' · ').pop();
  document.getElementById('db-switch-text').innerHTML = `El back de prod se va a conectar a <b>${esc(other.label)}</b> (${esc(endpoint)}). `
    + 'Render cambia <code>DB_URL</code> y vuelve a desplegar el back (unos 3 minutos); mientras tanto sigue con ' + esc(active?.label || 'la base actual') + '.';
  document.getElementById('db-switch-note').textContent = `Lo que se guardó en ${active?.label || 'la base actual'} y no está en ${other.label} `
    + 'no aparecerá en la app hasta que vuelvas a cambiar.';
  document.getElementById('db-switch-confirm').dataset.target = other.key;
  openModal('modal-db-switch');
}

async function confirmDbSwitch() {
  const btn = document.getElementById('db-switch-confirm');
  btn.disabled = true;
  try {
    await apiFetch('/admin/database/switch', { method: 'POST', body: JSON.stringify({ target: btn.dataset.target }) });
    closeModal('modal-db-switch');
    toast('Cambio enviado a Render: el back se está desplegando');
  } catch { } finally {
    btn.disabled = false;
    loadDatabase();
  }
}

async function loadOverview() {
  loadEnvironment();
  loadDatabase();
  loadNeonUsage();
  try {
    const [users, langs, exercises, vocab, ach, history] = await Promise.all([
      apiFetch('/users/count'), apiFetch('/languages/count'), apiFetch('/exercises/count'),
      apiFetch('/vocabulary/count'), apiFetch('/achievements/count'), apiFetch('/lesson-history/count')
    ]);
    document.getElementById('stat-users').textContent = users?.count ?? '—';
    document.getElementById('stat-langs').textContent = langs?.count ?? '—';
    document.getElementById('stat-exercises').textContent = exercises?.count ?? '—';
    document.getElementById('stat-vocab').textContent = vocab?.count ?? '—';
    document.getElementById('stat-ach').textContent = ach?.count ?? '—';
    document.getElementById('stat-history').textContent = history?.count ?? '—';
  } catch { }
  try {
    const [progress, ws, energy] = await Promise.all([
      apiFetch('/user-progress').catch(() => []),
      apiFetch('/writing-systems').catch(() => []),
      apiFetch('/admin/energy-count').catch(() => null)
    ]);
    document.getElementById('stat-progress').textContent = (progress?.content ?? progress ?? []).length;
    document.getElementById('stat-ws').textContent = (ws?.content ?? ws ?? []).length;
    // Registros de energía: un solo conteo (antes, una consulta por usuario)
    document.getElementById('stat-energy').textContent = energy?.count ?? '—';
  } catch { }
  try {
    const data = await apiFetch('/lesson-history');
    const rows = [...(data?.content ?? data ?? [])]
            .sort((a, b) => new Date(b.completedAt ?? b.completed_at ?? 0) - new Date(a.completedAt ?? a.completed_at ?? 0)).slice(0, 8);
    const body = document.getElementById('recent-lessons-body');
    if (!rows.length) { body.innerHTML = emptyHTML(); return; }
    body.innerHTML = `<table id="rec-table">
        <thead><tr><th>#</th><th>Usuario</th><th>Unidad</th><th>Performance</th><th>XP</th><th>Fecha</th></tr></thead>
        <tbody>${rows.map(r => `<tr>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.7rem;color:var(--muted)">${r.id}</td>
          <td>${userCell(r.userId ?? r.user_id)}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${unitLabel(r.unitId ?? r.unit_id)}</td>
          <td><span class="chip ${pct(r.performance)}">${((r.performance || 0) * 100).toFixed(0)}%</span></td>
          <td style="color:var(--amber);font-family:'IBM Plex Mono',monospace">+${r.earnedExp ?? r.earned_exp ?? 0}</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.72rem;color:var(--muted)">${fmtDate(r.completedAt ?? r.completed_at)}</td>
        </tr>`).join('')}</tbody></table>`;
  } catch { document.getElementById('recent-lessons-body').innerHTML = errorHTML(); }
  loadContentByLanguage();
}
