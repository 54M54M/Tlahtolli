// Monitor · Límites de uso (ct_settings)
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

/* ── LÍMITES DE USO (ct_settings) ── */
async function loadLimits() {
  const body = document.getElementById('limits-body'); body.innerHTML = loadingHTML();
  try {
    const r = await apiFetch('/admin/limits');
    body.innerHTML = `<h4 style="margin:8px 0 8px">Por usuario</h4>
      <table id="limits-table">
        <thead><tr><th>Límite</th><th>Máximo</th><th>En (minutos)</th><th>Por defecto</th><th>Usuarios con cuenta</th></tr></thead>
        <tbody>${(r.limits || []).map(l => `<tr>
          <td><strong>${esc(l.label)}</strong><div style="font-size:.7rem;color:var(--muted)">${esc(l.name)}</div></td>
          <td><input type="number" min="1" max="10000" id="lim-${l.name}-max" value="${l.max}" style="width:90px" /></td>
          <td><input type="number" min="1" max="1440" id="lim-${l.name}-win" value="${l.windowMin}" style="width:90px" /></td>
          <td style="font-size:.75rem;color:var(--muted)">${l.defaultMax} cada ${l.defaultWindowMin} min</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${l.tracked}</td></tr>`).join('')}</tbody></table>
      <h4 style="margin:24px 0 4px">Límites de cuenta (por IP)</h4>
      <div style="font-size:.72rem;color:var(--muted);margin-bottom:8px">Al llegar al máximo dentro de la ventana, la IP queda bloqueada el tiempo indicado</div>
      <table id="auth-limits-table">
        <thead><tr><th>Límite</th><th>Máximo</th><th>En (minutos)</th><th>Bloqueo (minutos)</th><th>Por defecto</th><th>IP bloqueadas</th></tr></thead>
        <tbody>${(r.auth || []).map(l => `<tr>
          <td><strong>${esc(l.label)}</strong><div style="font-size:.7rem;color:var(--muted)">${esc(l.name)} · cuenta ${esc(l.counts)}</div></td>
          <td><input type="number" min="1" max="10000" id="auth-${l.name}-max" value="${l.max}" style="width:90px" /></td>
          <td><input type="number" min="1" max="1440" id="auth-${l.name}-win" value="${l.windowMin}" style="width:90px" /></td>
          <td><input type="number" min="1" max="1440" id="auth-${l.name}-lock" value="${l.lockMin}" style="width:90px" /></td>
          <td style="font-size:.75rem;color:var(--muted)">${l.defaultMax} en ${l.defaultWindowMin} min · ${l.defaultLockMin} min</td>
          <td style="font-family:'IBM Plex Mono',monospace;font-size:.75rem">${l.blocked}</td></tr>`).join('')}</tbody></table>
      <div style="display:flex;flex-wrap:wrap;gap:12px;align-items:end;margin-top:16px">
        <div class="form-group" style="margin:0"><label>Reiniciar todos los contadores cada (min, 0 = nunca)</label>
          <input type="number" min="0" max="43200" id="lim-reset" value="${r.resetMin}" style="width:140px" /></div>
        <span style="font-size:.75rem;color:var(--muted)">Último reinicio: ${fmtDate(r.lastReset)}${r.nextReset ? ' · siguiente: ' + fmtDate(r.nextReset) : ''}</span>
      </div>
      <div style="display:flex;gap:8px;margin-top:16px">
        <button class="btn btn-primary" onclick="saveLimits()">Guardar</button>
        <button class="btn btn-ghost" onclick="resetLimits()">Reiniciar contadores ahora</button>
      </div>`;
    body.dataset.names = JSON.stringify((r.limits || []).map(l => l.name));
    body.dataset.auth = JSON.stringify((r.auth || []).map(l => l.name));
  } catch { body.innerHTML = errorHTML(); }
}
async function saveLimits() {
  const names = JSON.parse(document.getElementById('limits-body').dataset.names || '[]');
  const limits = names.map(n => ({ name: n, max: +document.getElementById(`lim-${n}-max`).value, windowMin: +document.getElementById(`lim-${n}-win`).value }));
  const authNames = JSON.parse(document.getElementById('limits-body').dataset.auth || '[]');
  const auth = authNames.map(n => ({ name: n, max: +document.getElementById(`auth-${n}-max`).value,
    windowMin: +document.getElementById(`auth-${n}-win`).value, lockMin: +document.getElementById(`auth-${n}-lock`).value }));
  try {
    await apiFetch('/admin/limits', { method: 'PUT', body: JSON.stringify({ limits, resetMin: +document.getElementById('lim-reset').value, auth }) });
    toast('Límites guardados ✓ · ya se aplican'); loadLimits();
  } catch { }
}
async function resetLimits() {
  if (!confirm('¿Reiniciar todos los contadores?\n\nQuien esté bloqueado por un límite (también por IP) podrá volver a intentarlo.')) return;
  try { await apiFetch('/admin/limits/reset', { method: 'POST' }); toast('Contadores reiniciados ✓'); loadLimits(); } catch { }
}
