# Respaldo de la base de Neon y copia en local (DBeaver)

Cómo sacar un respaldo completo de la base de producción en Neon (tablas, funciones, procedimientos, índices,
llaves, secuencias y datos), cargarlo en un PostgreSQL local y conectar ambas bases en DBeaver sin riesgo.

La copia local es **solo respaldo**: la base real de la app sigue siendo Neon.

> El respaldo trae datos reales (correos de usuarios y hashes de contraseñas). **Nunca lo subas al repo**
> (es público). Guárdalo fuera de la carpeta del proyecto.

## Rutas por equipo

| Equipo | Repo | Carpeta de respaldos |
|---|---|---|
| PC | `D:\source\omakase\tlahtolcalli` | `D:\source\omakase\db\respaldos` |
| Laptop | `D:\dev\source\tlahtolcalli` | `D:\dev\db\respaldos` |

En los comandos de abajo, `$dir` es la carpeta de respaldos del equipo donde estés.

---

## 1. Requisitos

- **PostgreSQL instalado en la PC** (instalador de EDB desde postgresql.org). Trae el servidor local y los
  clientes `pg_dump`, `pg_restore` y `psql`. Hoy está la versión **18** en `C:\Program Files\PostgreSQL\18\bin`.
  - La versión de `pg_dump` debe ser **igual o mayor** que la de Neon. En el SQL Editor de Neon:
    `select version();`
- **Datos de conexión de Neon**: panel de Neon → **Connect** con **«Connection pooling» desactivado**.
  El host debe ser el directo, **sin `-pooler`** (con el pooler `pg_dump` falla).
  - Host: `ep-xxxx.c-5.us-east-2.aws.neon.tech`
  - Usuario: `neondb_owner` · Base: `neondb` · Puerto: `5432`
  - Contraseña: la del rol en Neon (no se guarda en ningún archivo del repo).

### Si PowerShell no reconoce `pg_dump`

```
pg_dump : El término 'pg_dump' no se reconoce como nombre de un cmdlet...
```

Falta la carpeta `bin` en el PATH. Para encontrarla y agregarla en la ventana actual:

```powershell
Get-ChildItem "C:\Program Files\PostgreSQL" -Recurse -Filter pg_dump.exe -ErrorAction SilentlyContinue | Select-Object FullName
$env:Path += ";C:\Program Files\PostgreSQL\18\bin"
pg_dump --version
```

Para dejarlo fijo: Variables de entorno → `Path` → agregar `C:\Program Files\PostgreSQL\18\bin`.

---

## 2. Sacar el respaldo de Neon

Todo se corre en **PowerShell** en la PC o la laptop (no en el SQL Editor de Neon: ahí solo va SQL).

### Con `make` (recomendado)

Desde la raíz del repo:

```
make backup        # respaldo de Neon + carga en la base local tlahtolcalli
make backup-solo   # solo el respaldo (.dump), sin tocar la base local
```

El script pide el host de Neon y las contraseñas al correr. Por defecto guarda en `D:\dev\db\respaldos`
(la de la laptop). **En la PC** define una vez la carpeta de respaldos y abre una terminal nueva:

```powershell
setx BACKUP_DIR "D:\source\omakase\db\respaldos"
```

Opcional, en los dos equipos, para que no pida el host cada vez:
`setx NEON_HOST "ep-xxxx.c-5.us-east-2.aws.neon.tech"`.

### A mano

```powershell
$dir = "D:\source\omakase\db\respaldos"   # PC · en la laptop: D:\dev\db\respaldos
mkdir $dir -ErrorAction SilentlyContinue
$env:PGPASSWORD = "contraseña_de_neon"
$env:PGSSLMODE = "require"
pg_dump -h ep-xxxx.c-5.us-east-2.aws.neon.tech -U neondb_owner -d neondb -p 5432 `
  --format=custom --no-owner --no-acl --verbose `
  --file "$dir\tlahtolcalli_AAAA-MM-DD.dump"
Remove-Item Env:PGPASSWORD
Remove-Item Env:PGSSLMODE
```

- En `-h` va **solo el host**. No pegues la URL completa (`/neondb?sslmode=require&channel_binding=require`):
  el `&` rompe el comando en PowerShell. El SSL va en `PGSSLMODE`.
- Las comillas invertidas (`` ` ``) al final de línea unen el comando; no deben llevar espacios después.
- `--format=custom`: archivo comprimido que `pg_restore` puede cargar completo o por partes.
- `--no-owner --no-acl`: no copia dueños ni permisos de Neon (el rol `neondb_owner` no existe en local).
- `--schema-only`: agrégalo si solo quieres la estructura, sin datos.
- El respaldo enciende Neon unos segundos; después se vuelve a suspender solo.

Al terminar, la salida lista `extrayendo el contenido de la tabla «public.…»` por cada tabla y no muestra
ningún `error`.

---

## 3. Cargarlo en el PostgreSQL local

### Por qué no basta con `pg_restore` directo

Neon usa un PostgreSQL modificado: en el respaldo agrega a las columnas de algunas tablas
`ALTER TABLE … ALTER COLUMN … SET (pg_attver=…)`. El PostgreSQL normal no conoce esa opción
(`parámetro «pg_attver» no reconocido`), así que esas tablas no se crean y después fallan sus datos,
índices y llaves (la primera vez salieron 103 errores y solo 13 tablas).

La solución: pasar el respaldo a SQL, quitar esas líneas y cargarlo con `psql`.

### Pasos

`make backup` ya hace todo esto. A mano:

```powershell
$env:PGPASSWORD = "contraseña_del_postgres_local"
$env:PGCLIENTENCODING = "UTF8"
$dir = "D:\source\omakase\db\respaldos"   # PC · en la laptop: D:\dev\db\respaldos
$dump = "tlahtolcalli_AAAA-MM-DD.dump"

# 1. Respaldo → SQL
pg_restore --no-owner --no-acl -f "$dir\tlahtolcalli.sql" "$dir\$dump"

# 2. Quitar las líneas propias de Neon (UTF-8 sin BOM: conserva macrones y no rompe psql)
$lineas = [IO.File]::ReadAllLines("$dir\tlahtolcalli.sql", [Text.Encoding]::UTF8) | Where-Object { $_ -notmatch 'SET \(pg_attver=' }
[IO.File]::WriteAllLines("$dir\tlahtolcalli_local.sql", $lineas, (New-Object Text.UTF8Encoding($false)))

# 3. Base limpia y carga (se detiene en el primer error)
psql -U postgres -c "drop database if exists tlahtolcalli"
psql -U postgres -c "create database tlahtolcalli"
psql -U postgres -d tlahtolcalli -v ON_ERROR_STOP=1 -q -f "$dir\tlahtolcalli_local.sql"

# 4. Verificar
psql -U postgres -d tlahtolcalli -c "select count(1) as tablas from information_schema.tables where table_schema = 'public'"
psql -U postgres -d tlahtolcalli -c "select count(1) as usuarios from ta_users"

Remove-Item Env:PGPASSWORD
Remove-Item Env:PGCLIENTENCODING
```

- La contraseña es la del usuario `postgres` **del PostgreSQL local** (la que se puso al instalarlo), no la de Neon.
- Durante la carga salen varios `setval` con números: es normal (ajusta las secuencias).
- El conteo de `information_schema.tables` incluye vistas, así que puede salir una más que las tablas del
  esquema. Para ver cuáles:
  `select table_name, table_type from information_schema.tables where table_schema = 'public' order by 2, 1;`
- Si algo falla, `ON_ERROR_STOP` detiene la carga en el primer error y lo muestra.

Para actualizar la copia más adelante: saca un respaldo nuevo (paso 2) y repite el paso 3; la base local se
borra y se vuelve a crear.

---

## 4. DBeaver: ver la copia local

La conexión `localhost` muestra por defecto solo la base `postgres` (vacía). La copia está en `tlahtolcalli`:

1. Clic derecho en la conexión local → **Editar conexión** → pestaña **PostgreSQL** →
   marcar **«Mostrar todas las bases de datos»** → Aceptar.
2. Seleccionar la conexión y **F5**.
3. `tlahtolcalli` → Esquemas → `public` → Tablas.

---

## 5. DBeaver: conectar Neon marcada como producción

Esa conexión apunta a la base que usan **prod y dev al mismo tiempo**: un `update` o `delete` ahí afecta a
usuarios reales. Para pruebas usa la copia local.

### Crear la conexión

Base de datos → Nueva conexión → PostgreSQL:

| Pestaña | Campo | Valor |
|---|---|---|
| Ajustes de conexión → General | Host | `ep-xxxx.c-5.us-east-2.aws.neon.tech` (**sin `-pooler`**) |
| | Port / Database | `5432` / `neondb` |
| | Usuario / Contraseña | `neondb_owner` / la de Neon |
| SSL | Usar SSL / Modo SSL | ✅ / `require` (Neon no acepta conexiones sin SSL) |
| PostgreSQL | Mostrar todas las bases de datos | ☐ (solo `neondb`) |

### Marcarla como producción

| Sección (menú izquierdo) | Campo | Valor |
|---|---|---|
| General | Nombre de la conexión | `NEON · PRODUCCIÓN` |
| | Tipo de conexión | **Production**: la pinta de rojo y pide confirmar antes de ejecutar cambios |
| Ajustes de conexión → Inicialización | Auto-commit | ☐ (cada cambio queda pendiente hasta Commit; se puede hacer Rollback) |
| | Solo lectura (opcional) | ✅ si solo vas a consultar; se desmarca cuando haga falta escribir |

### Que no mantenga encendido a Neon

Neon se suspende tras unos minutos sin consultas (ahorra horas de cómputo del plan gratis). DBeaver lo
mantiene despierto mientras la conexión está abierta y consulta en segundo plano.

En **Ajustes de conexión → Inicialización**:

| Campo | Valor |
|---|---|
| Keep-Alive (en segundos) | `0` |
| Close idle connection after (in seconds) | `300` (con `0` nunca cierra) |

En esta versión de DBeaver estas opciones van **por conexión** (no hay ajuste global en Preferencias).

Al terminar de usarla: clic derecho → **Desconectar**.

---

## Resumen rápido

0. `make backup` hace los pasos 1 a 4 (en la PC, con `BACKUP_DIR` definido)
1. `pg_dump` desde Neon → `$dir\tlahtolcalli_AAAA-MM-DD.dump` (PC: `D:\source\omakase\db\respaldos` · laptop: `D:\dev\db\respaldos`)
2. `pg_restore -f` → `.sql` → quitar líneas `SET (pg_attver=…)` → `tlahtolcalli_local.sql`
3. `drop` / `create database tlahtolcalli` → `psql -v ON_ERROR_STOP=1 -f tlahtolcalli_local.sql`
4. Verificar tablas y usuarios
5. DBeaver: local con «Mostrar todas las bases de datos»; Neon como **Production**, sin pooler, keep-alive 0,
   cierre por inactividad 300 s y desconectar al terminar
