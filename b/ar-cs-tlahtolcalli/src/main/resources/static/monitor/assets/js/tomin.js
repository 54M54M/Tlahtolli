// Monitor · Tomīn: premios por jugar, retos de racha, precios del Tianquiz y repaso rápido (GET/PUT /api/admin/tomin)
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

async function loadTomin() {
  const body = document.getElementById('tomin-body'); body.innerHTML = loadingHTML();
  try {
    const r = await apiFetch('/admin/tomin');
    const groups = [];
    for (const s of r.settings || []) {
      let g = groups.find(x => x.name === s.group);
      if (!g) groups.push(g = { name: s.group, rows: [] });
      g.rows.push(s);
    }
    const sum = r.summary || {};
    const fmt = n => Number(n ?? 0).toLocaleString('es-MX');
    body.innerHTML = `
      ${sum.error ? `<p style="color:var(--coral);font-size:.8rem">${esc(sum.error)}</p>` : `
      <div class="stats-grid" style="margin:8px 0 16px">
        ${card('Tomīn en circulación', fmt(sum.tomin), `${fmt(sum.wallets)} costales`)}
        ${card('Chimalli guardados', fmt(sum.chimalli), 'máximo 2 por persona')}
        ${card('Ganados (30 días)', fmt(sum.earned30), 'lecciones, niveles y retos')}
        ${card('Gastados (30 días)', fmt(sum.spent30), 'chimalli y energía')}
      </div>`}
      ${groups.map(g => `
        <h4 style="margin:16px 0 8px">${esc(g.name)}</h4>
        <table>
          <thead><tr><th>Ajuste</th><th>Valor</th><th>Por defecto</th><th>Rango</th></tr></thead>
          <tbody>${g.rows.map(s => `<tr>
            <td><strong>${esc(s.label)}</strong><div style="font-size:.7rem;color:var(--muted)">${esc(s.key)}</div></td>
            <td><input type="number" min="${s.min}" max="${s.max}" data-tomin-key="${esc(s.key)}" value="${s.value}" style="width:90px" /></td>
            <td style="font-size:.75rem;color:var(--muted)">${s.def}</td>
            <td style="font-size:.75rem;color:var(--muted)">${s.min} a ${s.max}</td></tr>`).join('')}</tbody>
        </table>`).join('')}
      <div style="display:flex;gap:8px;margin-top:16px">
        <button class="btn btn-primary" onclick="saveTomin()">Guardar</button>
        <button class="btn btn-ghost" onclick="defaultTomin()">Poner valores por defecto</button>
      </div>`;
    body.dataset.defaults = JSON.stringify(Object.fromEntries((r.settings || []).map(s => [s.key, s.def])));
  } catch { body.innerHTML = errorHTML(); }
}

async function saveTomin() {
  const settings = [...document.querySelectorAll('#tomin-body [data-tomin-key]')]
    .map(i => ({ key: i.dataset.tominKey, value: Number(i.value) }));
  try {
    await apiFetch('/admin/tomin', { method: 'PUT', body: JSON.stringify({ settings }) });
    toast('Tomīn guardado ✓ · ya se aplica'); loadTomin();
  } catch { }
}

/** Llena los campos con los valores por defecto (falta Guardar). */
function defaultTomin() {
  const defs = JSON.parse(document.getElementById('tomin-body').dataset.defaults || '{}');
  document.querySelectorAll('#tomin-body [data-tomin-key]').forEach(i => { if (i.dataset.tominKey in defs) i.value = defs[i.dataset.tominKey]; });
  toast('Valores por defecto puestos · falta Guardar');
}

// ── Cartera de una cuenta (GET /api/admin/tomin/cuentas, /cuentas/{id}, POST /cuentas/{id}/ajuste) ──

const TOMIN_REASONS = {
  leccion: 'Lección', sin_errores: 'Sin errores', nivel_rapido: 'Nivel rápido', reto: 'Reto de racha', nivel: 'Subió de nivel',
  logro: 'Logro', chimalli: 'Compró chimalli', energia1: 'Compró +1 energía', energia3: 'Compró +3 energía', ajuste: 'Ajuste manual',
};

async function searchTominAccounts() {
  const q = document.getElementById('tomin-q').value.trim();
  const list = document.getElementById('tomin-accounts');
  document.getElementById('tomin-account').innerHTML = '';
  if (q.replace(/^@/, '').length < 2) { list.innerHTML = '<p style="color:var(--muted);font-size:.8rem">Escribe al menos 2 letras.</p>'; return; }
  list.innerHTML = loadingHTML();
  try {
    const rows = await apiFetch('/admin/tomin/cuentas?q=' + encodeURIComponent(q));
    list.innerHTML = rows.length ? `
      <table><thead><tr><th>Usuario</th><th>Correo</th><th>Tomīn</th><th>Chimalli</th><th></th></tr></thead>
      <tbody>${rows.map(r => `<tr>
        <td><strong>@${esc(r.username)}</strong></td><td style="font-size:.75rem;color:var(--muted)">${esc(r.email)}</td>
        <td>${Number(r.tomin).toLocaleString('es-MX')}</td><td>${r.chimalli}</td>
        <td><button class="btn btn-ghost" onclick="openTominAccount(${Number(r.id)})">Ver</button></td></tr>`).join('')}</tbody></table>`
      : '<p style="color:var(--muted);font-size:.8rem">Sin resultados.</p>';
  } catch { list.innerHTML = errorHTML(); }
}

async function openTominAccount(id) {
  const box = document.getElementById('tomin-account'); box.innerHTML = loadingHTML();
  try { renderTominAccount(await apiFetch('/admin/tomin/cuentas/' + id)); } catch { box.innerHTML = errorHTML(); }
}

function renderTominAccount(a) {
  const fmt = n => Number(n ?? 0).toLocaleString('es-MX');
  document.getElementById('tomin-accounts').innerHTML = '';
  document.getElementById('tomin-account').innerHTML = `
    <h4 style="margin:12px 0 8px">@${esc(a.username)} <span style="font-weight:400;color:var(--muted);font-size:.75rem">${esc(a.email)}</span></h4>
    <div class="stats-grid" style="margin:8px 0 12px">
      ${card('Saldo', fmt(a.tomin), 'tomīn')}
      ${card('Chimalli', a.chimalli, 'de 2')}
      ${card('Ganados en total', fmt(a.earned), 'para «Costal lleno» (500)')}
    </div>
    <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin-bottom:12px">
      <input id="tomin-adj-amount" type="number" placeholder="+20 o -20" style="width:110px" />
      <input id="tomin-adj-note" type="text" maxlength="200" placeholder="Motivo (obligatorio)" style="flex:1;min-width:180px" />
      <button class="btn btn-primary" onclick="adjustTomin(${Number(a.id)})">Aplicar</button>
    </div>
    <table><thead><tr><th>Fecha</th><th>Movimiento</th><th>Tomīn</th></tr></thead>
      <tbody>${(a.moves || []).map(m => `<tr>
        <td style="font-size:.75rem;color:var(--muted)">${fmtDate(m.created_at)}</td>
        <td>${esc(TOMIN_REASONS[m.reason] || m.reason)}${m.note ? `<div style="font-size:.7rem;color:var(--muted)">${esc(m.note)}</div>` : ''}</td>
        <td style="color:${m.amount < 0 ? 'var(--coral)' : 'var(--jade)'};font-weight:600">${m.amount > 0 ? '+' : ''}${m.amount}</td></tr>`).join('')
        || '<tr><td colspan="3" style="color:var(--muted)">Sin movimientos.</td></tr>'}</tbody></table>`;
}

async function adjustTomin(id) {
  const amount = Number(document.getElementById('tomin-adj-amount').value);
  const note = document.getElementById('tomin-adj-note').value.trim();
  if (!amount) { toast('Escribe una cantidad distinta de 0', true); return; }
  if (!note) { toast('Escribe el motivo', true); return; }
  if (!confirm(`${amount > 0 ? 'Dar' : 'Quitar'} ${Math.abs(amount)} tomīn: «${note}»?`)) return;
  try {
    renderTominAccount(await apiFetch(`/admin/tomin/cuentas/${id}/ajuste`, { method: 'POST', body: JSON.stringify({ amount, note }) }));
    toast('Ajuste aplicado ✓');
  } catch { }
}
