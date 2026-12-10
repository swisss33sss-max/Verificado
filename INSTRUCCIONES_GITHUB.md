# 🚀 Guía de Configuración - Sincronización con GitHub

## 📋 Requisitos previos

1. **Cuenta de GitHub** (gratuita)
2. **Navegador moderno** (Chrome, Firefox, Edge)
3. **5 minutos** de tu tiempo

---

## Paso 1: Crear Repositorio en GitHub

### 1.1 Acceder a GitHub
- Ve a: https://github.com
- Inicia sesión con tu cuenta
- Si no tienes cuenta, crea una en: https://github.com/signup

### 1.2 Crear Nuevo Repositorio
1. Click en el botón **"+"** en la esquina superior derecha
2. Selecciona **"New repository"**
3. Configurar:
   - **Repository name**: `verificado-data` (puedes usar otro nombre)
   - **Description**: "Datos de equipos - Aplicación Verificado"
   - **Visibility**: ⚠️ **Private** (importante para seguridad)
   - ✅ Marcar: **"Add a README file"**
   - ✅ Marcar: **"Initialize this repository with"**
   - **Add .gitignore**: None
4. Click en **"Create repository"**

### 1.3 Subir archivos iniciales
1. En tu repositorio recién creado, click en **"Add file"** → **"Upload files"**
2. Arrastra estos archivos desde tu carpeta del proyecto:
   - `equipos.json`
   - `estaciones.json`
3. En "Commit changes":
   - Message: `Configuración inicial`
4. Click en **"Commit changes"**

---

## Paso 2: Generar Token de Acceso Personal

### 2.1 Acceder a Settings
1. Click en tu **foto de perfil** (esquina superior derecha)
2. Click en **"Settings"**

### 2.2 Developer Settings
1. En el menú izquierdo, scroll hasta el final
2. Click en **"Developer settings"**

### 2.3 Crear Personal Access Token
1. Click en **"Personal access tokens"**
2. Click en **"Tokens (classic)"**
3. Click en **"Generate new token"** → **"Generate new token (classic)"**

### 2.4 Configurar Token
1. **Note**: `Verificado App` (descripción del token)
2. **Expiration**: 
   - `No expiration` (recomendado para uso personal)
   - O elige `90 days` si prefieres renovarlo
3. **Select scopes** (permisos):
   - ✅ Marcar: **`repo`** (Full control of private repositories)
     - Esto incluye automáticamente:
       - `repo:status`
       - `repo_deployment`
       - `public_repo`
       - `repo:invite`
       - `security_events`
4. Click en **"Generate token"** (al final de la página)

### 2.5 Copiar Token
⚠️ **MUY IMPORTANTE:**
- El token se mostrará **UNA SOLA VEZ**
- Empieza con `ghp_`
- Tiene ~40 caracteres
- **Cópialo inmediatamente** (Ctrl+C)
- Guárdalo en un lugar seguro (bloc de notas temporal)
- Si lo pierdes, tendrás que generar uno nuevo

Ejemplo de token:
```
ghp_1a2b3c4d5e6f7g8h9i0j1k2l3m4n5o6p7q8r
```

---

## Paso 3: Configurar la Aplicación

### 3.1 Abrir la Aplicación
1. Abre `index.html` en tu navegador
2. Verás la barra de GitHub en la parte superior (fondo oscuro)

### 3.2 Configurar Conexión
1. En **"Token GitHub"**:
   - Pega el token que copiaste (Ctrl+V)
   - Se verá como: `ghp_••••••••••••••••••`
   
2. En **"Repositorio"**:
   - Escribe: `tu-usuario/verificado-data`
   - Reemplaza `tu-usuario` con tu nombre de usuario de GitHub
   - Ejemplo: `juanperez/verificado-data`

3. Click en **"🔗 Conectar"**

### 3.3 Verificación
✅ Si todo está bien:
- Verás: **"✅ Sincronizado"** en verde
- Si había datos en GitHub, se cargarán automáticamente
- Si es la primera vez: **"✅ Conectado (sin datos previos)"**

❌ Si hay error:
- **"❌ Error HTTP 404"**: Verifica el nombre del repositorio
- **"❌ Error HTTP 401"**: Token inválido o expirado
- **"❌ Error HTTP 403"**: Token sin permisos suficientes

---

## Paso 4: Uso Normal

### 4.1 Sincronización Automática
- Cada cambio que hagas se guarda automáticamente
- Espera **2 segundos** después de cada cambio
- Verás:
  - **"⏳ Guardando..."** mientras sincroniza
  - **"✅ Sincronizado"** cuando termine

### 4.2 Cambios que se Sincronizan
- ✅ Cargar archivo Excel
- ✅ Registrar nuevo equipo
- ✅ Verificar equipo (escanear QR)
- ✅ Editar datos de equipo
- ✅ Cambiar ubicación
- ✅ Agregar observaciones
- ✅ Cambiar de hoja (Sheet)

### 4.3 Verificar Sincronización en GitHub
1. Ve a tu repositorio: `https://github.com/tu-usuario/verificado-data`
2. Verás actualizaciones en:
   - `equipos.json` - Datos de equipos
   - `estaciones.json` - Datos de estaciones de agua
3. Cada cambio tiene un commit con timestamp

### 4.4 Ocultar/Mostrar Barra
- Click en **"👁️ Ocultar"** para ocultar la barra
- La sincronización sigue activa
- Click nuevamente para mostrarla

---

## Paso 5: Usar en Múltiples Dispositivos

### 5.1 En otra Computadora
1. Copia la carpeta del proyecto
2. Abre `index.html`
3. Configura GitHub con el **mismo token y repositorio**
4. Click en **"🔗 Conectar"**
5. Los datos se cargarán automáticamente

### 5.2 Colaboración
- Varias personas pueden usar la misma configuración
- Todos verán los mismos datos
- Los cambios se sincronizan cada 2 segundos
- ⚠️ Evitar editar el mismo equipo simultáneamente

---

## 🔧 Solución de Problemas

### Problema: Token expirado
**Síntoma**: "❌ Error HTTP 401"
**Solución**:
1. Genera un nuevo token (Paso 2)
2. Reemplaza el token en la aplicación
3. Click en "🔗 Conectar"

### Problema: No sincroniza
**Síntoma**: Se queda en "⏳ Guardando..."
**Solución**:
1. Verifica tu conexión a internet
2. Verifica que el repositorio existe
3. Refresca la página (F5)

### Problema: Datos duplicados
**Síntoma**: Equipos aparecen dos veces
**Solución**:
1. Click en "⛓️‍💥 Desconectar"
2. Cierra todas las pestañas
3. Abre index.html
4. Vuelve a conectar

### Problema: Perdí el token
**Solución**:
1. No se puede recuperar
2. Genera un nuevo token (Paso 2)
3. Configura nuevamente

---

## 🔐 Seguridad

### Buenas Prácticas
✅ **SÍ hacer:**
- Usar repositorio **privado**
- Guardar el token en un lugar seguro
- Usar tokens con fecha de expiración si compartes la PC
- Revocar tokens que ya no uses

❌ **NO hacer:**
- Compartir el token públicamente
- Subir el token a Git
- Usar el mismo token para múltiples apps
- Dejar el token visible en capturas de pantalla

### Revocar Token
Si crees que tu token fue comprometido:
1. GitHub → Settings → Developer settings
2. Personal access tokens → Tokens (classic)
3. Encuentra tu token
4. Click en **"Delete"**
5. Genera uno nuevo

---

## 📊 Monitoreo

### Ver Historial de Cambios
1. Ve a tu repositorio en GitHub
2. Click en **"commits"** (arriba del listado de archivos)
3. Verás cada cambio con fecha y hora

### Ver Contenido del JSON
1. En GitHub, click en `equipos.json`
2. Verás el contenido formateado
3. Puedes copiar/descargar manualmente

---

## 🆘 Soporte

### Recursos
- **GitHub Docs**: https://docs.github.com
- **API GitHub**: https://docs.github.com/en/rest

### Contacto
Si tienes problemas:
1. Revisa esta guía paso a paso
2. Verifica los errores en la consola del navegador (F12)
3. Consulta con tu administrador de TI

---

## 📝 Notas Finales

- Los datos se guardan **simultáneamente** en IndexedDB (local) y GitHub (nube)
- Si GitHub falla, los datos locales se mantienen seguros
- La sincronización es **unidireccional**: Local → GitHub
- Para recuperar datos: Conecta desde otro dispositivo

**¡Listo! Ahora tus datos están sincronizados en la nube** 🎉
