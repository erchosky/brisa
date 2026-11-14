# Verificación actualizada · 13 de noviembre de 2026

## Cierre de usabilidad, navegación simplificada y barra de menús

- **213 XCTest, 0 fallos** tras la última edición mediante `bash scripts/check.sh` (Swift Testing reporta `0 tests in 0 suites`), compilación Debug/Release sin warnings de código, smoke checks CLI/MCP (`python3 scripts/smoke.py`) y paquete firmado localmente (`bash scripts/package.sh` + `codesign --verify --deep --strict --verbose=2 dist/Brisa.app` → `valid on disk`, `satisfies its Designated Requirement`).
  - `ToolsWorkflowTests` amplía a **12** pruebas en `BrisaAppTests`, incluyendo: `testMenuReviewActionOpensVerifiedCandidatesWhenFirstCategoryOnlyHasProtectedItems` (regresión Prioridad 1 con primera categoría protegida `VM y contenedores` y candidatos posteriores en `appCaches`), `testPrimaryLabelsAvoidImplementationJargonInSpanishAndEnglish` y `testUsabilityEdgeStatesZeroCandidatesPartialScanErrorAndCancelPreserveSafety` (cero candidatos con ítems protegidos, análisis parcial, cierre de error sin abrir ventana, persistencia de ruta y selección al reabrir el menú, y cancelación del plan sin mutar archivos).
  - Aislamiento de pruebas: `AppState` inyecta ahora `trashMover` también en `TrashOperations` (además de `ToolsCoordinator`), evitando cualquier traslado a `~/.Trash` durante las pruebas de inventario en sandbox.
- **Comprobación en vivo sobre la app empaquetada (`dist/Brisa.app`, lectura no destructiva y restauración de preferencias originales)**:
  - **Primer uso**: lanzado con `BrisaWelcomed = false`; muestra `WelcomeView` (`Empezar`) sin lanzar análisis ni limpiezas automáticas.
  - **Barra de menús (`MenuBarExtra`)**: inicio compacto (`Analizar` / `Analizar mi Mac` antes del análisis y `Revisar 9 archivos · 1,1 MB` después), `Explorar espacio`, `Más herramientas`, desplegable `Rendimiento en vivo` (`Memoria`, `CPU`, `GPU`, swap y presión de memoria), banner de análisis parcial (`Análisis parcial: faltan permisos en algunas carpetas`) y banner de error con botón de cierre sin abrir la ventana principal. Pulsar `Revisar (9)` abre `Archivos para revisar` (con `0 seleccionados · 0 KB`) en lugar de `VM y contenedores` (`34,9 GB` solo consulta); se verificó expansión de detalle (`OBS_debug.log`), selección, persistencia de ruta y selección al cerrar/reabrir el popover, revisión previa del plan inline (`Qué cambiará`, `Cuánto ocupa`, `Cómo se recupera`, `Detalles técnicos y reconstrucción` colapsado) y salida segura mediante `Cancelar`/`Esc`/volver sin borrar ni mover archivos. Abrir la ventana ocurrió únicamente con el botón explícito `Abrir ventana`.
  - **Ventana principal (ES Oscuro y EN Claro)**: comprobadas **Inicio** (`¿Qué quieres hacer?` con las 6 tarjetas en lenguaje común y `Rendimiento del Mac` colapsado), **Limpiar** (`Candidatos` separado de `Explorar espacio` + aviso de solo lectura y `Mapa de espacio`, `Duplicados` y `Avanzado` con `Proyectos`/`Cachés de paquetes`/`Docker`), **Aplicaciones** (detalle de `BBVA` con `Technical details` colapsado y `Possible shared data (2)` visible antes de confirmar), **Historial** (separación de traslados a Papelera frente a delta libre observado APFS), **Ajustes** (`Avanzado · Herramientas locales y conexión MCP` colapsado por defecto y desplegable con `Codex CLI`, `Claude Code`, `Antigravity CLI` y `brisa-mcp`) y paleta `⌘K`.
  - **Verificación guiada de comprensión (5 tareas)**: en la app empaquetada se comprobó visibilidad directa y sin buscador ni nombres técnicos internos para: *«quiero saber qué ocupa espacio»* (**Inicio > Explorar espacio**, **Limpiar > Explorar espacio** y barra de menús), *«quiero revisar qué puedo limpiar»* (**Inicio > Limpiar**, **Limpiar > Candidatos** y `Revisar N archivos` en barra de menús), *«quiero encontrar archivos repetidos»* (**Inicio > Buscar duplicados**, **Limpiar > Duplicados** y `Más herramientas`), *«quiero desinstalar una app»* (**Aplicaciones** en barra lateral, **Inicio > Aplicaciones** y `Más herramientas`) y *«quiero ver lo que hice antes»* (**Historial** en barra lateral e **Inicio > Historial**).
- **Alcance simulado vs. pendiente en vivo**:
  - Las pruebas destructivas de eliminación en inventario, artefactos, duplicados, gestores de paquetes, aplicaciones y Docker se ejecutaron con tiendas temporales, `MockWorkflowTrashMover` inyectado y transportes simulados, sin modificar proyectos, cachés ni la Papelera personal durante esta iteración.
  - **Observación con personas y accesibilidad**: la verificación de comprensión de las 5 tareas y la inspección por árbol de Accesibilidad (`AXTitle`/`AXDescription`/`AXIdentifier`) + navegación por teclado (`Tab`/`Esc`/`⌘K`) fueron ejecutadas de forma guiada por el agente; **no se ha observado a ningún usuario nuevo completar las tareas sin ayuda ni se ha realizado un recorrido manual auditivo completo con VoiceOver**.

## Implementación de 5 funciones de limpieza y experiencia barra de menús primero

- **210 XCTest, 0 fallos** ejecutados mediante `bash scripts/check.sh` (Swift Testing reporta `0 tests in 0 suites` al no tener casos declarados en ese framework). Desglose relevante de nuevas baterías:
  - `ProjectArtifactCleanupTests`: **4** pruebas (agrupación por proyecto/tecnología, bloqueo de rastreados en Git/subrepos/symlinks/actividad, cancelación parcial sin rollback falso).
  - `PackageManagerAdapterTests`: **4** pruebas (capacidades y diferencias entre Homebrew, npm, pnpm y Yarn, transporte estructurado simulado sin shell, errores/timeouts).
  - `ExactDuplicateTests`: **4** pruebas (canalización tamaño → preliminar → SHA-256 en streaming, hardlinks y exclusión de symlinks/cloud/app bundles, revalidación de identidad/hash ante modificación previa al traslado y conservación de ≥1 copia protegida).
  - `AppUninstallerTests`: **2** pruebas (niveles exclusivo/compartido/incierto/pendiente por privilegios, bloqueo de app del sistema o abierta con revalidación, cancelación parcial).
  - `DockerManagerTests`: **6** pruebas (indisponibilidad CLI/daemon, parseo JSON estructurado, protección por defecto de volúmenes, dependencias, revalidación y cancelación sin reversión falsa).
  - `ToolsWorkflowTests` (`BrisaAppTests`): **9** pruebas (pila de navegación inline en `MenuPanel`, casillas triestado, bloqueos visibles, persistencia de ruta, localización `Tools`/`MenuBar`/`Activity` en ES/EN, renders SwiftUI en claro/oscuro, flujos end-to-end en `ToolsCoordinator` y contabilidad `JournalSummary` sin doble contabilización de planes `plan-*`).
  - Resto de baterías existentes (`SafetyTests`: 22, `ReviewIntegrationTests`: 20, `ComprehensiveAuditTests`: 18, `CurrentAuditTests`: 25, `OperationTests`: 12, `PersistenceAndAgentTests`: 12, `AuditRegressionTests`: 10, `InventoryAndCatalogTests`: 10, `LocalizationAndTelemetryTests`: 10, `ProtocolTests`: 10, `DetectorsAndSpaceMapTests`: 8, `PresentationTests`: 7, `FinalCheckTests`: 4, `LifecycleAndOptimizationTests`: 4, `OptimizationTests`: 4, `LocalizationRuntimeTests`: 3, `BrandIdentityTests`: 2) todas en verde (`0` fallos).
- **Compilación Release y empaquetado**: `bash scripts/check.sh` completó la compilación Release y los smoke checks CLI/MCP (`python3 scripts/smoke.py`); `bash scripts/package.sh` generó `dist/Brisa.app` (enlace a `~/Library/Caches/dev.brisa.build/Brisa.app`), `dist/Brisa.zip`, `dist/brisa` y `dist/brisa-mcp`, con firma local verificada mediante `codesign --verify --deep --strict --verbose=2 dist/Brisa.app` (`valid on disk`, `satisfies its Designated Requirement`).
- **Comprobación visual y funcional en vivo sobre `dist/Brisa.app` empaquetada** (entornos aislados o lectura no destructiva, sin alterar proyectos, caches, Docker ni apps del usuario):
  - **Barra de menús (`MenuBarExtra`)**: popover compacto de inicio, expansión inline de categorías con selección individual/parcial triestado, motivo de bloqueo visible inline, botón de retorno y persistencia de ruta/selección al cerrar y reabrir, accesos rápidos a Herramientas y cambio dinámico ES/EN.
  - **Artefactos de proyectos**: comprobado sobre proyecto fixture desechable con bloqueo por symlink en `.build` frente a `node_modules` elegible y revisión completa de `OperationPlan` cancelada sin mutar archivos.
  - **Gestores de paquetes (lectura real)**: detectados en vivo `/opt/homebrew/bin/brew` (`7.0.12`), `/Users/erchosky/.nvm/versions/node/v22.23.2/bin/npm` (CAS), `pnpm` y `yarn` (`Classic v1`) con sus rutas de caché y capacidades diferenciadas en UI compacta y ventana principal; ejecución de borrado verificada mediante transporte simulado.
  - **Docker (lectura real)**: cliente + daemon `29.5.2` en ejecución detectados en vivo con desglose por separado de contenedores detenidos (`0`), imágenes (`2`), caché de compilación (`8`) y volúmenes (`3`) bloqueados por defecto hasta desbloqueo explícito; comandos destructivos probados mediante transporte JSON simulado.
  - **Desinstalador de aplicaciones (inspección real)**: inspeccionada app de terceros (`DaisyDisk` v4.34.2, Team `4CBU3JHV97`), separando artefactos exclusivos, contenedores protegidos por compartición con la app y componentes del sistema/launchd marcados como pendientes por privilegios sin ejecutar desinstalación real.
  - **Duplicados exactos y Actividad**: validado bloqueo localizado en `/tmp` (`S_IWOTH` público) en ES/EN y escaneo por tamaño/muestra/SHA-256 sobre fixture desechable en carpeta temporal privada; en una prueba previa aislada se comprobó también el traslado real a Papelera de un fixture binario desechable (`release-archive-copy.bin`, 393 KB), tras lo cual se corrigió en `JournalSummary` la doble suma de bytes entre `plan-*` e ítems `"trashed"` y la localización de mecanismo/ámbito en `ActivityView`.
- **Limitaciones y pendientes declarados**:
  - Las limpiezas destructivas reales sobre caches locales de Homebrew/npm/pnpm/Yarn, desinstalación real de aplicaciones instaladas y borrado/prune real sobre el daemon Docker quedan deliberadamente sin ejecutar en este Mac para proteger el entorno del usuario; su comportamiento se verifica con transportes simulados y fixtures desechables.
  - La CLI (`dist/brisa`) y el servidor MCP de solo lectura (`dist/brisa-mcp`) siguen limitados al inventario de 11 categorías, diagnósticos, mapa de espacio, selección y diario; los cinco nuevos flujos se coordinan y confirman nativamente en `BrisaApp`.
  - Siguen pendientes las comprobaciones manuales de VoiceOver completo, Developer ID/notarización, cuenta macOS distinta y sesiones prolongadas.

## Chequeo final de ciclo de vida y restauración

- **179 XCTest, 0 fallos** (173 anteriores + 6 nuevas), compilaciones Debug/Release y smoke CLI/MCP correctos. Registros, copias previas y parche en [el informe del chequeo final](../outputs/chequeo-final-2026-11-13/INFORME.md).
- Corregidos: espacio libre de la barra sin refresco con ventana cerrada; salida diferida que apagaba tareas recién iniciadas; publicación tardía de un análisis tras `shutdown`; restauración que no recibía las exclusiones actuales; filtro de ubicación que ignoraba el home configurado.
- Paquete reconstruido y firma ad hoc local verificada. App reabierta sin selección ni tareas activas y análisis real iniciado desde la interfaz: 3.381 elementos en ese momento, cobertura parcial explícita por permisos/lecturas no disponibles, sin error global. Se comprobaron Resumen y Agentes en la app empaquetada; no se ejecutaron agentes ni operaciones sobre la Papelera personal.
- Las restauraciones con exclusiones se prueban en fixtures desechables, no en la Papelera real. El refresco de barra cerrada se verifica mediante su ciclo de vida automatizado; esta pasada no incluye una medición prolongada de su cadencia en la barra real. Las validaciones manuales y de distribución pendientes del documento siguen pendientes.

## Optimización integral, telemetría y rendimiento

Tras el rework visual, la entrega 1 de localización/orientación (`RegenerationGuidance`, localización modular ES/EN, progreso libre en barra de menús y descubrimiento ampliado de agentes) y la optimización integral de telemetría, concurrencia UI y motor de análisis:

- **173 XCTest, 0 fallos**: `159` casos en `BrisaCoreTests` y `14` en `BrisaAppTests` (`scripts/check.sh` guardado en [after-check.log](../outputs/optimizacion-integral-2026-11-13/after-check.log)), compilación Debug y Release sin warnings de código, firma local (`codesign --verify --deep --strict`) y smoke CLI/MCP correctos.
- Comparativa reproducible Release antes/después (mismo equipo, volumen y carga; escenarios 1–10 en harness aislado y en vivo contra `dist/Brisa.app` y `dist/brisa`, más trazas `xctrace`, `sample`, `footprint` y `top`) documentada con tablas y artefactos en [INFORME.md](../outputs/optimizacion-integral-2026-11-13/INFORME.md).
- Verificaciones añadidas en código: paridad `IndexedFile.toJSONValue()` vs `JSONValue.encode`, vía rápida `Paths.isAlreadyNormalized` y `ReadAuthorizationPolicy`, pasada única `WorktreeAndProjectDetector.scanAll`, coherencia `InventoryQuery.filterUnsorted`/`SpaceMapBuilder`, ciclo de vida de temporizadores y cancelación/forzado de `LiveMetricsStore`, y escenario 10 aislado (hoja activa + consulta IPC `status` + cambios ES/EN/Sistema y apariencia sin fugas ni pérdida de estado).

## Auditoría integral posterior al rework de Antigravity

La revisión más reciente está en [Auditoría integral](../outputs/auditoria-integral-2026-11-13/INFORME.md), con copia previa, manifiestos, parche y registros. Se partió de los cambios de apariencia de Antigravity en la misma carpeta `/Users/erchosky/Documents/LevoCLIdecero`.

- **147 XCTest, 0 fallos**: 142 en BrisaCoreTests y 5 en BrisaAppTests. Debug, Release, firma local y smoke CLI/MCP correctos.
- Nueve pruebas nuevas reprodujeron fallos en las fuentes anteriores; la batería final incluye sus regresiones y casos de límites de cobertura, descubrimiento de aplicaciones, selección y proporciones del disco.
- Lecturas acotadas sin bloqueo por FIFO; cierre y rollback de recursos IPC; presupuestos contabilizados aun sin elementos resultantes; cobertura contextual parcial explícita; una misma condición de selección en lista, consultas, contadores y acciones.
- Los modos claro y oscuro se comprobaron visualmente y se restauró Automático. La ejecución real mantiene explícita la cobertura limitada; no se conceden permisos ni se prueban movimientos de archivos personales.
- Las pruebas de mover/restaurar usan archivos desechables y un destino de prueba. La hoja nativa se revisa y cancela; no equivale a una prueba positiva de la Papelera real.
- Sigue el aviso de obsolescencia de `--build-system native`; se mantiene el motor documentado que funciona en este workspace.

## Verificaciones anteriores

El estado de la intervención anterior está documentado en [Integración de revisiones](../outputs/integracion-revisiones-2026-11-13/INFORME.md). Se conserva como histórico junto con la simplificación visual posterior.

- **124 XCTest, 0 fallos**, Debug y Release, firma local y smoke CLI/MCP.
- Contabilidad asignada/lógica consistente, progreso por categoría, consultas validadas y correcciones de lectura/IPC cubiertas por regresiones.
- Lecturas IPC durante la hoja nativa de revisión verificadas (~12 ms). Se canceló y se comprobó que el diario y el archivo no cambiaron.
- Revisión visual de tema, lista inicial, progreso y pie fijo. La última pasada de interfaz se interrumpió al bloquearse el Mac; `validation.json` registra su alcance final. No se afirma un recorrido completo de VoiceOver.
- Los permisos protegidos no se infieren de una ruta guardada. Bookmarks persistentes de lectura pendientes. No se han concedido permisos nuevos ni movido archivos del usuario.
- Los tiempos observados son snapshots, no un benchmark de FPS ni una comparación antes/después.

Registros: `outputs/integracion-revisiones-2026-11-13/`. Auditorías anteriores: `outputs/auditoria-correcciones-2026-11-13/` y `outputs/rediseno-panel-2026-11-13/`.

## Simplificación visual posterior

Se reorganizaron Resumen y Archivos para mostrar primero nombre, ubicación, tamaño y un único estado. Los datos técnicos quedan desplegables y la revisión inferior solo aparece con selección. Build Release, firma local y smoke CLI/MCP correctos; lista, detalles, búsqueda y selección/deselección comprobados en la app real. BrisaCore no cambia y no se ha repetido su suite de 124 pruebas para este cambio visual. Véase [el informe](../outputs/simplificacion-interfaz-2026-11-13/INFORME.md).

---

## Histórico de la verificación anterior

# Informe de verificación · Brisa 0.1.0

Fecha: **12 de noviembre de 2026**, Europe/Madrid. Se distingue compilación, pruebas automatizadas, observación de interfaz y comprobaciones pendientes. No se declara paridad completa ni certificación de seguridad.

## Entorno ejecutado

| Dato | Valor observado |
| --- | --- |
| Sistema | macOS 27.2.1, build 26B131 |
| Arquitectura del equipo | arm64 |
| Xcode | 27.2, build 27B52 |
| Swift | 6.4.2, swiftlang-6.4.2.1.9 |
| Target mínimo declarado | macOS 14; no equivale a probado en macOS 14 |
| Motor de compilación usado | SwiftPM native, actualmente obsoleto pero disponible en este toolchain |
| Firma aplicada | Ad hoc local, hardened runtime; sin Developer ID ni notarización |

## Automatización ejecutada (pruebas en fixtures temporales)

`bash scripts/check.sh` terminó correctamente con **61 pruebas XCTest, 0 fallos**, compilación Release y smoke checks de los ejecutables. El resumen «0 tests» que imprime al final Swift Testing corresponde a otro framework de pruebas sin casos; no sustituye el resultado de los 61 casos XCTest.

| Grupo | Casos | Qué se verificó |
| --- | --- | --- |
| SafetyTests | 22 | Clasificación y edad; extensiones conservadoras; protecciones; rutas canónicas; /private/var; nombres invisibles/multilínea; symlinks; hardlinks; permisos; sustitución y cambios de identidad; exclusión Git; cancelación y presupuesto; raíces solapadas. |
| OperationTests | 10 | Movimiento y restauración en fixture; archivo abierto entre análisis y acción con lsof real; padre reciente; cambios después del análisis; no sobrescritura al restaurar; fuente ausente; cancelación; selección duplicada; sesión de agente reconocida; retención ante archivo bloqueado/abierto. |
| ProtocolTests | 10 | JSON de éxitos/errores; fechas ISO 8601; opciones/filtros CLI; validación de solicitudes; socket real del mismo UID y modos; segundo servidor; rechazo de directorio permisivo; handshake MCP; ausencia de herramientas destructivas; esquema; presupuesto de llamadas. |
| PersistenceAndAgentTests | 10 | Store privado y permisos; rechazo de symlinks/archivos públicos; alteración de diario; conclusiones vinculadas a IDs/tamaños/elegibilidad; texto de inyección inerte; timeout de proceso controlado; métricas reales; repositorio Git temporal limpio, sucio y bloqueado; detección NVM sin ejecutar el binario ni reclamar autenticación. |
| InventoryAndCatalogTests | 9 | Carga del catálogo propio `brisa-catalog.json` (11 categorías, 399 reglas, 145 `listOnly`, 21 reglas primarias por categoría, ausencia de marcas de terceros); carga verificada desde layout `.app/Contents/Resources` (`app_bundle`); directorios ocultos permitidos (`.colima/_lima/_disks`, `.cargo`, `.vscode`, `.codex/sessions`) frente a bloqueo de `.ssh`, `.gnupg`, `.aws`, `.colima/_lima/_config`, `.env` y memoria de Claude; expansión acotada de `**/...` con anclas `near`, `inside` y `notInside`; resolución por especificidad sin doble contabilización (`claimedPaths` e inodos hardlink); imágenes dispersas de VM (`allocatedBytes` < `logicalBytes` == `virtualCapacityBytes`, `reclaimableBytes == 0`); bloqueo de limpieza en `listOnly`, `neverTicked`, adaptador tipado, condiciones no verificadas (`keepNewest`) y procesos activos; distinción de estados `measured`, `empty`, `not_installed` y `partial` (cancelación); filtros de las 11 categorías en CLI y MCP sin herramientas destructivas. |

Los smoke checks ejecutaron los binarios reales para comprobar ayuda/versión JSON, errores de opciones y códigos de salida; stdio MCP con initialize, tools/list y herramientas no permitidas; argumentos de rutas no aceptados y tramas sobredimensionadas. También verificaron que la limpieza de snapshots rechaza el workspace y conserva un archivo externo al encontrar un symlink dentro del fixture temporal.

Las pruebas de operaciones e inventario usan fixtures temporales aislados. Mantienen `lstat`, `opendir`/`readdir`, `lsof`, identidad y operaciones de archivo reales dentro del home ficticio temporal. No usan la Papelera real ni modifican datos reales del usuario.

## App, CLI y MCP reales (observaciones no destructivas en este Mac)

Se construyó el paquete final con `bash scripts/package.sh`. `codesign --verify --deep --strict --verbose=2` confirmó el bundle local válido y su designated requirement. El artefacto ejecutable está en `~/Library/Caches/dev.brisa.build/Brisa.app`, con enlace en `dist/Brisa.app`; `dist/Brisa.zip` es el bundle autocontenido sin metadatos de FileProvider.

Se verificó la carga del catálogo propio desde el bundle `.app` en ejecución (`"catalogSource": "app_bundle"`) y se ejecutó un análisis real completo (`./dist/brisa analyse --json`, finalizado en ~6 s) con las 11 categorías en la UI nativa (popover y ventana principal), CLI (`./dist/brisa categories --json`, `./dist/brisa findings --category <cat> --json`) y servidor MCP (`./dist/brisa-mcp` con `index_summary`, `large_items` y `list_items`).

Resultados reales puntuales observados en este equipo (**606 elementos indexados, 45.463.687.168 bytes asignados (~45,46 GB), 625.528.635.674 bytes lógicos (~625,53 GB), 26.664.960 bytes recuperables (~26,66 MB)**):

| Categoría | Estado observado | Elementos | Reglas con coincidencia / definidas | Tamaño asignado (APFS) | Tamaño lógico | Capacidad virtual | Espacio recuperable | Observación real |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `vm_containers` (VM y contenedores) | `measured` | 21 | 4 / 16 | 34.001.772.544 B (~34,00 GB) | 614.079.664.836 B (~614,08 GB) | 613.878.896.545 B (~613,88 GB) | 0 B | Incluye disco disperso de Colima/Lima (`~/.colima/_lima/_disks/colima`, 19,09 GB asignados vs. 85,90 GB lógicos/virtuales, proceso activo `limactl`), `claudevm.bundle` (11,76 GB asignados) y `com.docker.docker/Data/vms` (1,77 GB asignados vs. 494,33 GB lógicos/virtuales). Todo en `inventory_only`, `selectionAllowed: false`. |
| `app_caches` (Cachés de aplicaciones) | `measured` | 107 | 18 / 46 | 3.258.486.784 B (~3,26 GB) | 3.211.943.787 B (~3,21 GB) | — | 0 B | Incluye `GoogleUpdater/crx_cache` (1,08 GB), `Adobe Camera Raw 2` (905 MB) y `Caches/Adobe` (566 MB, proceso activo `Adobe Desktop Service`). |
| `package_caches` (Cachés de paquetes) | `measured` | 18 | 15 / 69 | 1.628.459.008 B (~1,63 GB) | 1.600.779.196 B (~1,60 GB) | — | 0 B | Incluye `Homebrew/downloads` (604,8 MB), `Caches/colima` (332,4 MB) y `Caches/pnpm` (175,5 MB). |
| `developer_caches` (Cachés de desarrollo) | `measured` | 14 | 10 / 20 | 34.205.696 B (~34,21 MB) | 30.410.503 B (~30,41 MB) | — | 0 B | Incluye `Code/CachedExtensionVSIXs`, `Code/logs` y `com.microsoft.VSCode`. |
| `editor_extensions` (Extensiones de editores) | `measured` | 22 | 3 / 4 | 1.032.175.616 B (~1,03 GB) | 998.321.713 B (~998,32 MB) | — | 0 B | Extensiones en `~/.vscode/extensions` (`continue`, `geminicodeassist`, etc.), todas `inventory_only` (`selectionAllowed: false`). |
| `toolchains_sdks` (Toolchains y SDK) | `measured` | 19 | 9 / 38 | 2.616.619.008 B (~2,62 GB) | 2.600.973.057 B (~2,60 GB) | — | 0 B | Incluye releases de `codex/packages/app-server-daemon` (bloqueadas con `locked_unverified_condition` por `keepNewest: 1` y proceso activo `codex`), Rustup y Node/NVM. |
| `agent_editor_history` (Historial de agentes y editores) | `measured` | 120 | 7 / 9 | 1.339.318.272 B (~1,34 GB) | 1.327.273.920 B (~1,33 GB) | — | 0 B | Incluye `~/.codex/sessions` (1,27 GB), `~/.gemini/tmp` (34,9 MB) y `Code/User/workspaceStorage`, medidos exclusivamente por metadatos POSIX (`lstat`/`readdir`) sin leer conversaciones ni credenciales; todos `inventory_only`. |
| `temporary_files` (Archivos temporales) | `measured` | 59 | 1 / 1 | 128.229.376 B (~128,23 MB) | 127.836.051 B (~127,84 MB) | — | 0 B | Entradas en `/private/tmp` y `/private/var/folders/.../T` pertenecientes al UID del usuario. |
| `logs_crashes` (Registros y fallos) | `measured` | 120 | 10 / 21 | 249.978.880 B (~249,98 MB) | 246.310.264 B (~246,31 MB) | — | 26.622.577 B | Incluye `~/.codex/cache`, `Library/Logs/CreativeCloud` y archivos `.log` individuales antiguos (> 30 días) verificados por `SafetyPolicy`. |
| `app_leftovers` (Restos de aplicaciones) | `measured` | 106 | 3 / 7 | 1.174.441.984 B (~1,17 GB) | 1.305.122.347 B (~1,31 GB) | — | 0 B | Candidatos en `Application Support` y `Preferences` filtrados contra aplicaciones instaladas y prefijos del sistema; todos `inventory_only` (`selectionAllowed: false`). |
| `downloads_installers` (Descargas e instaladores) | `no_access` | 0 | 0 / 7 | 0 B | 0 B | — | 0 B | Indica explícitamente `Sin acceso (permisos del sistema requeridos)` porque `~/Downloads` y `~/Desktop` están protegidos por TCC en macOS cuando la app no tiene Full Disk Access ni esa carpeta añadida manualmente en Ajustes. No se sustituye la falta de acceso por `0 B`. |

Otras comprobaciones reales realizadas:

- Bienvenida visible con explicación de permisos, ausencia de análisis automático y funcionamiento sin IA.
- Panel con CPU, memoria y disco medidos; GPU y salud física indicadas como no disponibles.
- ⌘K abrió la paleta con foco en la búsqueda; la navegación desde ella abrió Ajustes.
- Ajustes mostró las dos raíces iniciales, exclusiones, notificaciones desactivadas y límites de funciones.
- Se observaron español e inglés y se corrigió el refresco de etiquetas al cambiar idioma. La app se dejó en español.
- La búsqueda de aplicaciones redujo el catálogo a Visual Studio Code; su vista previa mostró app, identificador y coincidencias exactas, junto con la indisponibilidad explícita de desinstalación.
- El panel de agentes mostró ejecución desactivada. La CLI confirmó `Codex CLI` en NVM, `Claude Code` en `~/.local/bin/claude` y `Antigravity CLI` en `~/.local/bin/agy` (de los 11 descriptores configurados), con autenticación no comprobada y ejecución desactivada.
- Se consultaron mediante la CLI real `status`, `categories`, `findings` (para las 11 categorías), `agents`, `journal`, `protected`, `routine` y `update`; sus respuestas fueron JSON válido. Una solicitud `clean` sin selección devolvió error y el diario permaneció vacío. `routine` y `update` declararon `available:false`.
- Se consultó `brisa-mcp` contra la app abierta (`initialize`, `notifications/initialized`, `index_summary`, `large_items` con `category: "vm_containers"`, `list_items` con `category: "package_caches"`), verificando el desglose real y la ausencia de herramientas destructivas.

No se ejecutó limpieza, desinstalación, cierre de procesos ni restauración sobre datos reales del usuario. No se modificó ni ejecutó nada de `/Users/erchosky/Documents/LevoCLI`. No se concedió Full Disk Access, no se solicitó permiso de notificaciones ni se ejecutó proveedor alguno.

## Revisión de arquitectura y amenazas

Se realizó una revisión independiente y de solo lectura mediante la guía **Codex Security threat-model**, sin iniciar un scan de vulnerabilidades. Sus hechos materiales se cotejaron con consumidores y 60 anclas de código. Se aclararon la comparación con UID real, el presupuesto cooperativo de análisis, las obligaciones de nuevos consumidores de BrisaCore y que el puente MCP no aísla a procesos que ya comparten la cuenta.

El documento de privacidad y amenazas del proyecto está en [THREAT_MODEL.md](THREAT_MODEL.md). La revisión detallada, con recursos efectivos, escenarios y calibración, se conserva en el [artefacto administrado de Codex Security](/Users/erchosky/.codex/state/plugins/codex-security/scans/LevoCLIdecero/artifacts-8734844aa29bbeb136298f280d01d6f7415e2db957eef61b7356a545b1951949/threatmodel.md). Ese enlace es local al equipo de desarrollo; no es un servicio externo ni una dependencia de ejecución.

La revisión no demuestra atomicidad ante un proceso hostil de la misma cuenta que cambie rutas en la última ventana de movimiento. Tampoco autentica externamente un diario reescrito por su propietario. Esas limitaciones figuran explícitamente en la documentación.

## Incidencias resueltas durante construcción

1. El motor predeterminado de SwiftPM quedó bloqueado al planificar tests. Se utilizó `--build-system native` y se documentó su estado de obsolescencia.
2. Se observaron cambios de timestamps subsegundo sin cambios de hash, además de atributos FileProvider/FinderInfo en el workspace. Esos cambios provocaban diagnósticos de entradas modificadas y rechazos de firma. Los scripts congelan las entradas en un temporal, firman fuera del workspace y entregan ZIP limpio más copia ejecutable local. No se modificó la configuración de sincronización del usuario.
3. Foundation normalizaba `/private/var` a `/var`, un symlink del sistema. Se sustituyó esa normalización por una puramente léxica para candidatos y realpath únicamente para ubicaciones del sistema. Las pruebas correspondientes pasan.
4. Se detectaron etiquetas que no refrescaban idioma y un descubrimiento de proveedores que omitía NVM. Se corrigieron y verificaron; el descubrimiento sigue sin ejecutar proveedores.

## Verificación pendiente

| Pendiente | Motivo / procedimiento necesario |
| --- | --- |
| Papelera real y restauración macOS | Prueba manual con archivos desechables explícitos, confirmación visual, reinicio, nombre en colisión y destino ausente; no se sustituyó por el fixture. |
| Diálogo destructivo positivo | Falta una prueba de UI que confirme y cancele una selección controlada con el backend de sistema. El código lo centraliza y las rutas sin selección/MCP se probaron, pero no se afirma cobertura manual completa del diálogo positivo. |
| VoiceOver, contraste, zoom y prueba con usuarios | Se verificó el árbol AX, contrastes claro/oscuro, `Tab`/`Esc`/`⌘K` y la revisión guiada de 5 tareas; faltan un recorrido auditivo manual completo con VoiceOver y observación de usuarios nuevos sin ayuda. |
| Popover de barra de menús | Recorrido completo verificado en vivo mediante AX/capturas en `dist/Brisa.app` separado de la ventana principal (análisis, candidatos, selección, persistencia, plan y cancelación). |
| Notificaciones y TCC | No se pidieron permisos para probar; falta autorización/denegación y entrega real, con elección del propietario. |
| Segunda cuenta local | IPC del mismo UID y modos probados; falta intento de conexión desde otro UID real. |
| Carreras adversariales de namespace | Se prueban cambios entre análisis y acción, no todas las intercalaciones entre la última revisión y la API por ruta. |
| Reinicio del sistema y larga duración | Se reinició la app, no el Mac. Falta suspend/reanudar, sesión, volúmenes externos y monitorización prolongada. |
| macOS e Intel distintos | Solo el sistema y arquitectura descritos arriba se ejecutaron. |
| Distribución | Sin Developer ID, notarización, Gatekeeper en otro Mac ni feed de actualizaciones firmado. |
| Funciones avanzadas | Ejecución aislada de agentes, autenticación de proveedores, Apple Intelligence y eliminación oficial de worktrees/simuladores siguen sin implementar. No se ofrecen como funcionales. |

## Evidencia local y reproducción

Los registros generados están bajo `test-results/` (ignorados por Git): `swift-test.log`, `release-build.log`, `package.log`, snapshots de respuestas CLI y `source-snapshot.json`. Este último fija el inventario SHA-256 de código Swift, pruebas, scripts e Info.plist revisados. Los logs contienen rutas locales; revisa sus metadatos antes de compartirlos.

```sh
bash scripts/check.sh
bash scripts/package.sh
open dist/Brisa.app
./dist/brisa status --json
```

`scripts/demo.sh` reproduce la integración en temporales y abre la app con una consulta de estado; no solicita limpiar datos reales.
