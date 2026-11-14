# Entrega 1 — Resumen técnico y transición a Entrega 2

Fecha: 13 de noviembre de 2026  
Referencia base: `outputs/comparacion-levocli-2026-11-13/INFORME.md`

---

## 1. Cambios incorporados en Entrega 1

1. **Indicador opcional de GB libres en la barra de menús**
   - `Preferences.showMenuBarFreeSpace` (valor predeterminado `false`, retrocompatible con JSON previos sin esta clave) y `AppState.showMenuBarFreeSpace`.
   - `Formatting.menuBarFreeGigabytes(_:)` formatea GB decimales enteros (`freeBytes / 1_000_000_000`, o `< 1 GB` si es menor de 1 GB) para evitar oscilaciones continuas de anchura al cambiar fracciones decimales.
   - `MenuBarStatusLabel` en `Sources/BrisaApp/BrisaApp.swift` observa directamente `LiveMetricsStore` sobre el snapshot existente, sin añadir ningún timer adicional ni invalidar el panel principal en cada refresco de métricas.
   - Control opcional localizado (`ES`/`EN`) en Ajustes (`SettingsView`) mediante la clave `settings.menuBarFreeSpace`.

2. **Rutas adicionales de detección CLI de agentes**
   - `AgentDiscovery` (`Sources/BrisaCore/Commands.swift`) añade búsqueda acotada para:
     - `claude`: `~/.claude/local`
     - `grok`: `~/.grok/bin`
     - `opencode`: `~/.opencode/bin`
     - `codex`: `/Applications/Codex.app/Contents/Resources` (cuando `includeSystemLocations == true`), `~/Applications/Codex.app/Contents/Resources` y `~/.t3/tools/codex/*/bin` ordenados numéricamente en orden descendente (máximo 50 versiones) sin seguir enlaces simbólicos en el listado del directorio padre.
   - Todos los candidatos se validan mediante `lstat`/`stat`/`access(..., X_OK)` exigiendo archivo regular ejecutable (descarta directorios con `+x`, enlaces rotos, FIFO/sockets o segmentos de recorrido), sin ejecutar ningún binario ni inspeccionar credenciales (`authentication = "unknown_not_inspected"`, `executionEnabled = false`).
   - `ProcessInspector.isAgentExecutable` permanece sin cambios.

3. **Guía de regeneración por familia al desplegar elementos**
   - `CatalogRule.regenBehavior` se propaga a `IndexedFile.regenBehavior` desde `CategoryDetector.scan` (`Sources/BrisaCore/CategoryDetector.swift`). El campo es opcional (`String? = nil`) para mantener compatibilidad con escaneos serializados anteriores.
   - `RegenerationGuidance` (`Sources/BrisaCore/RegenerationGuidance.swift`) normaliza `regenBehavior` (`rebuilds`/`rebuilt`, `downloads`, `gone`, `unknown`) y resuelve explicaciones propias bilingües (`ES`/`EN`) para las familias del catálogo (qué es, qué se pierde y qué coste tiene regenerarlo), coherentes cuando una misma familia combina comportamientos distintos.
   - `InventoryItemDetails` (`Sources/BrisaApp/InventoryItemRow.swift`) muestra esta guía solo al desplegar la fila, manteniendo la fila colapsada limpia, y expone el modo de regeneración en `Detalles técnicos` / `Technical details`.

---

## 2. Qué se necesita para continuar con Entrega 2 («inventario más inteligente»)

Entrega 2 amplía la inteligencia del inventario de solo lectura **sin relajar** `SelectionPolicy`, `SafetyPolicy` ni las restricciones de limpieza actuales. Debe mantener separadas cuatro capas: **descubrimiento**, **evaluación tipada de condiciones**, **presentación** y **operaciones**.

### 2A. Evaluadores de versiones actuales, fijadas y antiguas (`keepNewest`, `keepBy`, `keepActive`, `keepPinned`)
- **Punto de partida en catálogo:** 64 reglas base tienen condición no verificada (43 citan `keepNewest` y 43 citan `keepBy`, con solapamientos entre gestores de versiones, SDKs, toolchains y extensiones de editores).
- **Trabajo requerido:**
  - Introducir un evaluador tipado en `BrisaCore` (por ejemplo `VersionConditionEvaluator`) que devuelva evidencia estructurada por elemento (`estado: activa | fijada | sustituida | indeterminada`, referencia que la fija y versión comparada) sin desactivar `hasUnverifiedCondition` de forma genérica ni preseleccionar nada automáticamente.
  - Leer de forma segura y acotada archivos declarativos o de enlace cuando aplique (`.nvmrc`, `.node-version`, `.tool-versions`, symlinks `current`/`default` locales sin salir del ámbito permitido, manifiestos `.obsolete` de editores), ignorando lecturas fallidas o ambiguas hacia estado `unverified`.
  - Mostrar el motivo en `InventoryItemDetails` (por qué se conserva una versión frente a otra) manteniendo invariantes las protecciones de selección hasta contar con evidencia completa y pruebas con fixtures.

### 2B. Estado de simuladores, runtimes y dispositivos emparejados
- **Referencias:** contratos conceptuales de `simulatorDevice`, `deviceBuild`, `SimulatorRuntimes` y `PairedDevices` en `decompiled_swift/LevoModel.swift`.
- **Trabajo requerido:**
  - Crear un lector propio en `BrisaCore` (por ejemplo `SimulatorInspector`) que cruce metadatos locales bajo `~/Library/Developer/CoreSimulator` y `~/Library/Developer/Xcode` (y opcionalmente salida JSON validada de `xcrun simctl list -j` si el entorno dispone de Xcode, con degradación limpia a no disponible si no existe) sin ejecutar mutaciones ni asumir su presencia.
  - Distinguir simuladores en ejecución, dispositivos cuyo runtime ya no existe, dispositivos emparejados (`watchOS` / accesorios activos) y carpetas `DeviceSupport` asociadas a versiones activas.
  - Añadir fixtures deterministas en `Tests/BrisaCoreTests` cubriendo ausencia de Xcode, runtimes huérfanos y simuladores activos.

### 2C. Comparación explícita de copias y series de versiones de aplicaciones (`AppCopies`, `VersionSeries`)
- **Punto de partida:** `ApplicationDiscovery` ya distingue aplicaciones homónimas por ruta, pero no agrupa ni compara variantes lado a lado.
- **Trabajo requerido:**
  - Añadir agrupación por `bundleIdentifier` entre `/Applications`, `~/Applications` y raíces inspeccionadas para comparar versión (`CFBundleShortVersionString` y `CFBundleVersion`), ubicación, tamaño asignado y fecha de modificación.
  - Mostrar la comparación en `ApplicationsView` como información comparativa de solo lectura: compartir `bundleIdentifier` no demuestra copias redundantes ni autoriza borrado automático (p. ej. canales beta, versiones fijadas o herramientas auxiliares).

---

## 3. Queda reservado para Entrega 3

- Adaptadores tipados por gestor de paquetes para las 11 reglas bloqueadas con `requiresTypedAdapter` (`pod`, `npm`, `bun`, `pip`, `uv`, `pre-commit`, `go build/mod`, `dotnet`, `mise`, `tart`), con descubrimiento validado del ejecutable, comprobación de alcance/versión, confirmación explícita y resultado verificable (sin ejecutar cadenas de `cleanCommand`).
- Coordinador incremental de análisis (`AnalysisCadence` / `AnalysisCoordinator`) con vigencias por tipo y política energética/batería.
- Plantillas opcionales de rutinas (`routine-templates.json`) centradas inicialmente en avisos/análisis pasivo y nunca en limpieza automática.
