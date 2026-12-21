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

async function loadOverview() {
  loadEnvironment();
  loadNeonUsage();
  try {
    const [users, langs, exercises, vocab, ach, lessons, history] = await Promise.all([
      apiFetch('/users/count'), apiFetch('/languages/count'), apiFetch('/exercises/count'),
      apiFetch('/vocabulary/count'), apiFetch('/achievements/count'),
      apiFetch('/lessons/count'), apiFetch('/lesson-history/count')
    ]);
    document.getElementById('stat-users').textContent = users?.count ?? '—';
    document.getElementById('stat-langs').textContent = langs?.count ?? '—';
    document.getElementById('stat-exercises').textContent = exercises?.count ?? '—';
    document.getElementById('stat-vocab').textContent = vocab?.count ?? '—';
    document.getElementById('stat-ach').textContent = ach?.count ?? '—';
    document.getElementById('stat-lessons').textContent = lessons?.count ?? '—';
    document.getElementById('stat-history').textContent = history?.count ?? '—';
  } catch { }
  try {
    const [progress, ws, energyUsers] = await Promise.all([
      apiFetch('/user-progress').catch(() => []),
      apiFetch('/writing-systems').catch(() => []),
      apiFetch('/users').catch(() => [])
    ]);
    document.getElementById('stat-progress').textContent = (progress?.content ?? progress ?? []).length;
    document.getElementById('stat-ws').textContent = (ws?.content ?? ws ?? []).length;
    // Contar registros de energía existentes
    const uList = energyUsers?.content ?? energyUsers ?? [];
    const energyResults = await Promise.allSettled(uList.map(u => apiFetch(`/energy/user/${u.id}`)));
    document.getElementById('stat-energy').textContent = energyResults.filter(r => r.status === 'fulfilled').length;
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
