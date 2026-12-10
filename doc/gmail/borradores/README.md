# Borradores de respuesta en Gmail

Un Google Apps Script en la cuenta **contacto.tlahtolcalli@gmail.com**. Cada 15 minutos revisa los correos nuevos de `Tlahtolcalli/Revisar`, `Tlahtolcalli/Reportar` y `Tlahtolcalli/Proponer` y deja en **Borradores** una respuesta con la plantilla: el banner de Toch, el saludo, los datos del reporte y la firma.

**Nunca envía nada.** Tú revisas el borrador, escribes la respuesta y das Enviar.

| Llega | Tipo | Va dirigido a |
|---|---|---|
| `[Revisar] Ejercicio · …` (back) | ejercicio | Reply-To (correo del usuario) |
| `[Reportar] Perfil · …` (back) | perfil | Reply-To (correo del usuario) |
| `[Revisar] …` desde la landing | corrección | remitente |
| `[Reportar] …` desde la landing | error | remitente |
| `[Proponer] …` | propuesta | remitente |

- No consulta Neon, así que la base no se despierta.
- Los hilos procesados quedan con la etiqueta `Tlahtolcalli/Borrador listo`.
- Si no encuentra a quién responder (un reporte viejo sin Reply-To), el hilo queda con la etiqueta `Tlahtolcalli/Sin correo`.

## Requisitos

1. **Back** desplegado con el Reply-To en los reportes (`ReportService` + `EmailSender`).
2. **Front** de prod desplegado con `public/mail/banner-*.png`. Comprueba que abra https://tlahtolcalli.netlify.app/mail/banner-revisando.png

## Instalación (una sola vez, desde la compu)

1. Entra a https://script.google.com con la cuenta **contacto.tlahtolcalli@gmail.com**.
2. Da clic en **Nuevo proyecto** y renómbralo `Tlahtolcalli · Borradores`.
3. Borra lo que trae `Código.gs`, pega el contenido de `Code.gs` y guarda (Ctrl+S).
4. En la barra de arriba elige la función **`instalar`** y da **Ejecutar**.
5. Google pide permisos: **Revisar permisos**, luego tu cuenta, luego *Configuración avanzada*, luego *Ir a Tlahtolcalli · Borradores (no seguro)* y al final **Permitir**. Dice "no seguro" porque el script es tuyo y no está verificado por Google.
6. En el registro debe salir `Listo: activador creado…`. Puedes confirmarlo en el menú izquierdo, en ⏰ **Activadores**: aparece `crearBorradores` cada 15 min.

`instalar` marca como ya procesado lo que hay en el buzón. Así no se te llena Borradores con reportes viejos.

## Probar

- En el editor, elige **`probarUltimoReporte`** y da **Ejecutar**. Crea un borrador del último reporte de ejercicio dirigido a ti mismo; en el registro sale a quién iría de verdad.
- O manda un reporte desde la app y espera hasta 15 min.

## Responder

1. En Gmail abre **Borradores**.
2. Abre el borrador y reemplaza el recuadro amarillo **✏️ ESCRIBE AQUÍ TU RESPUESTA** por tu mensaje.
3. Si cambia el estado, ajusta la fila **Estado** (p. ej. `Correcta: Notōka`, `Corregido en 4.10.1`).
4. Si quieres otro banner, borra la imagen y usa *Insertar foto*, luego *Dirección web (URL)*, con uno de estos:
   - `https://tlahtolcalli.netlify.app/mail/banner-corregido.png`: ya se corrigió
   - `https://tlahtolcalli.netlify.app/mail/banner-aclaracion.png`: no era error / explicación
   - `https://tlahtolcalli.netlify.app/mail/banner-revisando.png`: en revisión
   - `https://tlahtolcalli.netlify.app/mail/banner-propuesta.png`: propuestas
5. Envía.

Edítalos desde Gmail web: la app del cel puede perder el formato al editar un borrador con diseño.

## Cambiar algo

Todo está al inicio de `Code.gs`:
- `CONFIG`: URL de banners, firma, cada cuántos minutos corre.
- `TYPES`: asunto, texto inicial y filas de la tabla de cada tipo.

Si cambias `EVERY_MINUTES`, vuelve a ejecutar `instalar`.

`plantilla-respuesta.html` es la misma plantilla para usarla a mano: se abre en Chrome, se copia y se pega en un correo nuevo.
