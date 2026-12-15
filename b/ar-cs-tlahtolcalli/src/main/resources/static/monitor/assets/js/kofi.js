// Monitor · Ko-fi: avisos del webhook (GET /api/admin/kofi) y ligar a una cuenta los que llegaron con un correo
// que no es de ninguna cuenta (POST /api/admin/kofi/{messageId}/asignar con { username }).
// Script clásico (sin módulos): comparte variables y funciones con los demás archivos de /monitor/assets/js.

const KOFI_PLAN = { support: ['Support', 'chip-purple'], plus: ['Plus', 'chip-amber'] };
const KOFI_KIND = { Donation: 'Donación', 'Shop Order': 'Compra en la tienda', Commission: 'Comisión' };

async function loadKofi() {
  const body = document.getElementById('kofi-body'); body.innerHTML = loadingHTML();
  const only = document.getElementById('kofi-status').value === 'pending';
  try {
    const all = await apiFetch('/admin/kofi') || [];
    paintKofiBadge(all.filter(k => k.pending).length);
    const rows = only ? all.filter(k => k.pending) : all;
    if (!rows.length) {
      body.innerHTML = `<div class="empty"><p>${only ? 'No hay avisos sin asignar ✓' : 'Todavía no llega ningún aviso de Ko-fi'}</p></div>`;
      return;
    }
    body.innerHTML = `<table id="kofi-table">
      <thead><tr><th>Fecha</th><th>De</th><th>Tipo</th><th>Monto</th><th>Plan</th><th>Cuenta</th></tr></thead>
      <tbody>${rows.map(kofiRow).join('')}</tbody></table>`;
  } catch { body.innerHTML = errorHTML(); }
}

function kofiRow(k) {
  const plan = KOFI_PLAN[k.plan];
  const kind = k.kind === 'Subscription' || k.is_sub ? `Suscripción${k.tier_name ? ' · ' + esc(k.tier_name) : ''}` : esc(KOFI_KIND[k.kind] || k.kind);
  const amount = k.amount != null ? `${Number(k.amount).toLocaleString('es-MX', { minimumFractionDigits: 2 })} ${esc(k.currency || '')}` : '—';
  let account;
  if (k.pending) {
    account = `<div style="display:flex;gap:6px">
        <input type="text" placeholder="usuario" data-kofi-user="${esc(k.message_id)}" style="width:130px"
               onkeydown="if(event.key==='Enter')assignKofi('${esc(k.message_id)}')" />
        <button class="btn btn-primary btn-sm" onclick="assignKofi('${esc(k.message_id)}')">Asignar</button></div>`;
  } else if (k.username) {
    account = `${userCellByName(k.username)}`;
  } else {
    account = `<span style="color:var(--muted);font-size:.75rem">${k.plan ? 'Aplicado' : 'No da plan'}</span>`;
  }
  return `<tr>
    <td style="white-space:nowrap">${fmtDate(k.received_at)}</td>
    <td><strong>${esc(k.from_name || '—')}</strong><div style="font-size:.7rem;color:var(--muted)">${esc(k.email || 'sin correo')}</div></td>
    <td style="font-size:.8rem">${kind}</td>
    <td style="white-space:nowrap">${amount}</td>
    <td>${plan ? `<span class="chip ${plan[1]}">${plan[0]}</span>` : '<span style="color:var(--muted)">—</span>'}</td>
    <td>${account}</td></tr>`;
}

function userCellByName(name) {
  return `<div class="u-cell">${avatarHTML(name)}<span>@${esc(name)}</span></div>`;
}

async function assignKofi(messageId) {
  const input = document.querySelector(`[data-kofi-user="${CSS.escape(messageId)}"]`);
  const username = (input?.value || '').trim().replace(/^@/, '');
  if (!username) { toast('Escribe el usuario de la cuenta', true); input?.focus(); return; }
  try {
    await apiFetch(`/admin/kofi/${encodeURIComponent(messageId)}/asignar`, { method: 'POST', body: JSON.stringify({ username }) });
    toast(`Plan asignado a @${username} ✓`);
    loadKofi();
  } catch { }
}

function paintKofiBadge(n) {
  const b = document.getElementById('kofi-badge'); if (!b) return;
  b.textContent = n; b.style.display = n ? 'inline-block' : 'none';
}
