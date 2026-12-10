# 📦 Sistema de Almacenamiento de la Aplicación Verificado

## Resumen
**NO hay base de datos tradicional (SQL, MySQL, PostgreSQL, etc.)**. La aplicación funciona 100% en el navegador usando tecnologías de almacenamiento web nativas (vanilla):

---

## 🗄️ Bases de Datos Utilizadas

### 1. **IndexedDB** (Base de datos principal)
IndexedDB es una base de datos NoSQL integrada en todos los navegadores modernos. Funciona de forma asíncrona y puede almacenar grandes cantidades de datos estructurados, incluyendo archivos y blobs.

#### **Base de Datos 1: EquiposImageDB**
📍 **Ubicación**: Almacenada en el navegador (Chrome, Firefox, Edge, etc.)
📍 **Versión**: 2
📍 **Nombre**: `EquiposImageDB`

**Object Stores (tablas):**

##### a) `images` (Almacena imágenes capturadas)
- **keyPath**: `id` (nombre del archivo de imagen)
- **Contenido**: 
  ```javascript
  {
    id: "serie_del_equipo.jpg",
    dataUrl: "data:image/jpeg;base64,/9j/4AAQSkZJRg..." // Imagen en Base64
  }
  ```
- **Propósito**: Guardar fotos capturadas con la cámara de equipos registrados

##### b) `excelData` (Almacena datos del Excel)
- **keyPath**: `id` (siempre es `'currentExcel'`)
- **Contenido**:
  ```javascript
  {
    id: 'currentExcel',
    allSheetsData: {
      'Sheet1': [{...}, {...}],
      'Sheet2': [{...}, {...}]
    },
    allSheetsHeaders: {
      'Sheet1': ['Ubicación Técnica', 'Equipo', 'Número de Serie', ...],
      'Sheet2': [...]
    },
    sheetNames: ['Sheet1', 'Sheet2'],
    currentSheetName: 'Sheet1',
    data: [{...}, {...}], // Datos de la hoja actual
    headers: ['Ubicación Técnica', 'Equipo', ...],
    fileName: 'Inventario',
    savedAt: '2024-01-15T10:30:00.000Z'
  }
  ```
- **Propósito**: Guardar todos los datos del archivo Excel cargado, incluyendo:
  - Datos de equipos
  - Ubicaciones
  - Series
  - **Marcas y Modelos** ✅
  - Fechas de calibración
  - Observaciones
  - Referencias a imágenes
  - Estado de verificación

---

#### **Base de Datos 2: EstacionesAguaDB**
📍 **Ubicación**: Almacenada en el navegador
📍 **Versión**: 3
📍 **Nombre**: `EstacionesAguaDB`

**Object Stores (tablas):**

##### a) `preventivos` (Mantenimientos preventivos)
- **keyPath**: `id` (auto-incremental)
- **Índice**: `estacionId`
- **Contenido**:
  ```javascript
  {
    id: 1,
    estacionId: 'A',
    fecha: '2024-01',
    observaciones: 'Cambio de filtros',
    createdAt: '2024-01-15T10:30:00.000Z'
  }
  ```

##### b) `correctivos` (Mantenimientos correctivos)
- **keyPath**: `id` (auto-incremental)
- **Índice**: `estacionId`
- **Contenido**: Similar a preventivos

##### c) `suministros` (Entregas de consumibles)
- **keyPath**: `id` (auto-incremental)
- **Índice**: `estacionId`
- **Contenido**:
  ```javascript
  {
    id: 1,
    estacionId: 'A',
    fecha: '2024-01-15',
    cartucho: 'Sí',
    filtro: 'No',
    lampara: 'Sí',
    observaciones: 'Reemplazo rutinario',
    createdAt: '2024-01-15T10:30:00.000Z'
  }
  ```

##### d) `volumenes` (Consumo de agua)
- **keyPath**: `id` (auto-incremental)
- **Índice**: `estacionId`
- **Contenido**:
  ```javascript
  {
    id: 1,
    estacionId: 'B',
    mes: '2024-01',
    litros: 15420.50,
    observaciones: 'Consumo normal',
    createdAt: '2024-01-15T10:30:00.000Z'
  }
  ```

##### e) `certificados` (Certificados con imágenes)
- **keyPath**: `id` (auto-incremental)
- **Índice**: `estacionId`
- **Contenido**:
  ```javascript
  {
    id: 1,
    estacionId: 'C',
    fecha: '2024-01-15',
    descripcion: 'Certificado de calidad del agua',
    imageData: 'data:image/jpeg;base64,...',
    createdAt: '2024-01-15T10:30:00.000Z'
  }
  ```

---

### 2. **localStorage** (Respaldo secundario)
📍 **Ubicación**: Almacenado en el navegador
📍 **Límite**: ~5-10 MB

**Key utilizada:**
- `verificado_excel_backup`: Copia de respaldo del Excel para compatibilidad con `ver_equipos.html`

**Contenido**: Similar al objeto guardado en `excelData` de IndexedDB

**Propósito**: 
- Respaldo del Excel en caso de que IndexedDB falle
- Permitir que `ver_equipos.html` acceda a los datos sin compartir contexto de IndexedDB

---

## 📂 Estructura de Datos del Excel

Cuando se carga un archivo Excel, se guarda en memoria y en IndexedDB con esta estructura:

```javascript
globalDataRaw = [
  {
    "Ubicación Técnica": "IC-SM-CAT-02-LAB",
    "Equipo": "Analizador de Gases",
    "Número de Serie": "SC2566AW000912",
    "Marca": "Siemens",        // ✅ NUEVO - Ahora se guarda
    "Modelo": "RAPIDPoint 500", // ✅ NUEVO - Ahora se guarda
    "Verificado": "✅",
    "Imagen 1": "SC2566AW000912.jpg",
    "Imagen 2": "",
    "Fecha de Calibración": "2024-06-15",
    "Observaciones": "Equipo operativo"
  },
  // ... más equipos
]
```

---

## 🔄 Flujo de Datos

### Al cargar el Excel:
1. Usuario selecciona archivo `.xlsx`
2. SheetJS (XLSX.js) parsea el archivo
3. Datos se cargan en `globalDataRaw` (memoria JavaScript)
4. Datos se guardan en IndexedDB (`excelData`)
5. Respaldo en localStorage (`verificado_excel_backup`)

### Al capturar una imagen:
1. Usuario toma foto con cámara
2. Imagen se convierte a Base64 (comprimida)
3. Se guarda en IndexedDB (`images`) con ID = nombre de archivo
4. Referencia del nombre se guarda en la fila del Excel
5. Imagen se descarga automáticamente al dispositivo

### Al exportar:
1. Datos se leen de `globalDataRaw`
2. SheetJS convierte datos a formato Excel
3. Archivo `.xlsx` se genera y descarga
4. **Las imágenes NO se incluyen en el Excel** (solo referencias)
5. Para imágenes: usar botón "⬇️ Exportar Imágenes" (genera ZIP)

---

## 🔍 Cómo Acceder a los Datos (Dev Tools)

### Ver IndexedDB en Chrome DevTools:
1. Abrir DevTools (F12)
2. Ir a **Application** (Aplicación)
3. En el panel izquierdo: **Storage > IndexedDB**
4. Expandir:
   - `EquiposImageDB`
     - `images` → Ver todas las imágenes guardadas
     - `excelData` → Ver datos del Excel
   - `EstacionesAguaDB`
     - `preventivos`, `correctivos`, etc.

### Ver localStorage:
1. En DevTools → **Application > Local Storage**
2. Seleccionar el dominio
3. Buscar key: `verificado_excel_backup`

---

## 💾 Respaldo y Exportación

### Exportar Excel:
- **Botón**: "📥 Exportar Excel"
- **Formato**: `.xlsx`
- **Incluye**: Todos los datos, marcas, modelos, verificaciones
- **NO incluye**: Las imágenes (solo referencias)

### Exportar Imágenes:
- **Botón**: "⬇️ Exportar Imágenes"
- **Formato**: `.zip`
- **Incluye**: Todas las imágenes capturadas
- **Uso**: Descomprimir y usar con el Excel

### Importar Imágenes:
- **Botón**: "📤 Importar Imágenes"
- **Formato**: `.zip` (generado por exportación)
- **Efecto**: Restaura todas las imágenes en IndexedDB

### Exportar Estaciones:
- **Botón**: "💾 Exportar Datos"
- **Formato**: `.json`
- **Incluye**: Todos los mantenimientos, suministros, volúmenes y certificados

---

## ⚠️ Limitaciones y Consideraciones

### Almacenamiento:
- **IndexedDB**: Límite ~50MB - 1GB (depende del navegador)
- **localStorage**: Límite ~5-10 MB
- **Imágenes**: Comprimidas automáticamente a ~100KB cada una

### Persistencia:
- ✅ Datos persisten entre sesiones del navegador
- ✅ Sobreviven al cerrar pestañas
- ⚠️ Se borran si:
  - Usuario limpia datos del navegador
  - Modo incógnito (se borra al cerrar)
  - Desinstalar el navegador
  - Cambiar de dispositivo

### Sincronización:
- ❌ NO hay sincronización entre dispositivos
- ❌ NO hay respaldo en la nube
- ✅ Cada navegador tiene su propia base de datos
- ✅ Usar exportación manual para transferir datos

---

## 🛠️ Mantenimiento de Datos

### Limpiar todos los datos:
```javascript
// En la consola del navegador:

// Limpiar Excel e imágenes
indexedDB.deleteDatabase('EquiposImageDB');

// Limpiar estaciones
indexedDB.deleteDatabase('EstacionesAguaDB');

// Limpiar localStorage
localStorage.removeItem('verificado_excel_backup');
```

### Ver tamaño utilizado:
```javascript
// En la consola del navegador:
navigator.storage.estimate().then(estimate => {
  console.log(`Usado: ${(estimate.usage / 1024 / 1024).toFixed(2)} MB`);
  console.log(`Disponible: ${(estimate.quota / 1024 / 1024).toFixed(2)} MB`);
});
```

---

## 📋 Resumen Final

| Tecnología | Propósito | Capacidad | Persistencia |
|------------|-----------|-----------|--------------|
| **IndexedDB (EquiposImageDB)** | Excel + Imágenes | 50MB-1GB | Permanente* |
| **IndexedDB (EstacionesAguaDB)** | Estaciones de agua | 50MB-1GB | Permanente* |
| **localStorage** | Respaldo Excel | 5-10 MB | Permanente* |
| **Memoria (globalDataRaw)** | Datos activos | RAM | Solo sesión actual |

**Permanente = Hasta que el usuario limpie datos del navegador*

---

## 🎯 Conclusión

**NO hay base de datos "vanilla" tradicional**. Todo se almacena usando:
- **IndexedDB**: Base de datos NoSQL del navegador (principal)
- **localStorage**: Almacenamiento clave-valor del navegador (respaldo)
- Ambas son tecnologías web estándar, no requieren servidor ni instalación

**Ventajas:**
✅ No requiere servidor
✅ Funciona offline
✅ Rápido y eficiente
✅ Privacidad (datos solo en el dispositivo)

**Desventajas:**
❌ No hay respaldo automático en la nube
❌ Limitado a un navegador/dispositivo
❌ Se pierde si se borra el navegador
❌ No hay colaboración multi-usuario
