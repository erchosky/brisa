# Información aprovechable de LevoCLI para Brisa

Revisión local del 12 de noviembre de 2026. Proyecto de destino: `/Users/erchosky/Documents/LevoCLIdecero`. Carpeta de referencia, inspeccionada sin modificar: `/Users/erchosky/Documents/LevoCLI`.

## Conclusión

La información más útil es el catálogo declarativo bajo `Resources`, que ya contiene las categorías solicitadas. Puede orientar rutas, clasificación y condiciones que debemos implementar y probar en Brisa. El código antiguo de `Sources` solo cubre una parte de ese catálogo y tiene comportamientos que no deben trasladarse. Los archivos de `decompiled_swift` son interfaces reconstruidas, no implementaciones recuperadas.

Esta revisión fue estática. No se ejecutó el programa antiguo, sus scripts, agentes, comandos de limpieza ni instaladores. Tampoco se comprobó que cada patrón del catálogo corresponda a una ruta presente o vigente en este Mac. Los números siguientes cuentan **definiciones**, no instalaciones, archivos encontrados ni espacio recuperable.

## 1. Fuentes prioritarias

Las rutas de esta tabla son relativas a `/Users/erchosky/Documents/LevoCLI`.

| Archivo | Contenido comprobado | Utilidad |
| --- | --- | --- |
| `Resources/LevoKit_LevoHints.bundle/Contents/Resources/hints.json` | 399 reglas, 825 patrones y 399 IDs distintos | Referencia principal para construir detectores y su clasificación. |
| `Resources/LevoKit_LevoHints.bundle/Contents/Resources/groups.json` | 30 grupos con campos `group`, `whatItIs`, `whySafe`, `howItComesBack` | Taxonomía y contexto; redactar explicaciones propias verificadas. |
| `Resources/LevoKit_LevoAgent.bundle/Contents/Resources/agents.json` | 12 descriptores | Referencia para descubrir CLI y entender opciones de adaptadores, sin ejecutarlos ni copiar su configuración automáticamente. Incluye Apple Intelligence y comando personalizado: no son 12 CLI instalados. |
| `Resources/LevoKit_LevoHints.bundle/Contents/Resources/routine-templates.json` | 8 plantillas | Posible referencia futura; no es necesario activar rutinas para implementar el inventario. |
| `Sources/LevoCore/DiskScanner.swift` | 7 familias de escaneo programadas directamente | Ejemplos de ubicaciones y medición, con limitaciones importantes. |
| `Sources/LevoCore/Models.swift` | Modelos `CleanItem` y `CleanGroup` | Ideas para agrupación y estado de selección; los valores predeterminados no son apropiados para Brisa. |
| `agents.md` | Descripción funcional del producto de referencia | Contexto documental, no evidencia de que el prototipo local implemente esas funciones ni instrucciones para instalar o configurar nada. |
| `decompiled_swift/` y `decompiled/` | Declaraciones reconstruidas y símbolos | Nombres y posibles responsabilidades; no contienen un motor completo listo para importar. |

### Por qué el catálogo no basta con estar en la carpeta

La búsqueda de `hints.json`, `groups.json`, `HintMatcher`, `LevoHints`, `agents.json` y `routine-templates` en `LevoCLI/Sources` y su `Package.swift` no encontró referencias. El manifiesto tampoco declara esos JSON como recursos de los targets. El `DiskScanner.scanAll` llama a siete escáneres concretos: Xcode, simuladores, paquetes, navegadores, descargas, logs e historiales.

Por tanto, **el catálogo está presente, pero no está conectado a ese escáner local**. Importar el escáner antiguo por sí solo no habilita las 399 reglas ni las categorías de la captura.

Evidencia: `Sources/LevoCore/DiskScanner.swift:24`, `Sources/LevoCore/DiskScanner.swift:42` y el manifiesto `Package.swift` de la carpeta de referencia.

## 2. Correspondencia con la captura

| Categoría solicitada | Grupo del catálogo | Reglas | Con `listOnly: true` |
| --- | --- | ---: | ---: |
| VM y contenedores | Virtual machines and containers | 16 | 15 |
| Cachés de apps | App caches | 46 | 5 |
| Cachés de paquetes | Package caches | 69 | 9 |
| Cachés de desarrollo | Developer tool caches | 20 | 1 |
| Extensiones de editores | Editor extensions | 4 | 4 |
| Toolchains y SDK | Toolchains and SDKs | 38 | 21 |
| Historial de agentes y editores | Agent and editor history | 9 | 9 |
| Archivos temporales | Temporary files | 1 | 0 |
| Registros y fallos | Logs and crash reports | 21 | 1 |
| Restos de apps | App leftovers | 7 | 7 |
| Descargas e instaladores | Downloads and installers | 7 | 2 |

Son 238 reglas entre estos once grupos. Para la categoría visual de desarrollo también pueden resultar pertinentes `Xcode build data` (8 reglas), `Build output` (51) y otras familias. Hay que decidir su agrupación y deduplicar resultados, no sumarlos ciegamente.

De las 30 definiciones de grupo, tres no tienen reglas directas en este JSON: `Document versions`, `Version series` y `App copies`. El archivo por sí solo no demuestra cómo se generan esas categorías.

### Evidencia importante sobre inventario y limpieza

El catálogo completo contiene 142 reglas de solo inventario. Los historiales, extensiones y restos de apps están todos marcados `listOnly: true` en los grupos anteriores; 15 de 16 reglas de VM también.

Esto respalda separar visualización de autorización para limpiar: una máquina virtual grande puede y debe aparecer aunque su eliminación esté deshabilitada. `listOnly: false` tampoco demuestra que un archivo sea seguro: faltan comprobaciones y las políticas propias de Brisa siguen mandando. Los campos `neverTicked` y `tier: never` deben conservar su intención protectora.

## 3. Esquema real del catálogo

Todos los registros incluyen `id`, `group`, `label`, `patterns`, `tier` y `listOnly`. Además se observaron:

| Campo | Registros que lo incluyen | Interpretación para el portado |
| --- | ---: | --- |
| `smartRule` | 280 | Condiciones en lenguaje natural; requieren lógica tipada y evidencia, no ejecución del texto. |
| `rule` | 321 | Descripción de una condición; no es una comprobación implementada. |
| `comesBack` | 387 | Información sobre regeneración; contrastar y redactar una explicación propia. |
| `near` | 60 | Anclas de proyecto; evita clasificar cualquier carpeta `build` o `node_modules` fuera de contexto. |
| `cleanCommand` | 11 | Referencia de operación; no ejecutar strings del JSON ni tratarlos como comandos autorizados. |
| `inside` | 7 | Restricción contextual que debe evaluarse. |
| `notInside` | 2 | Restricción contextual que debe evaluarse. |
| `neverTicked` | 3 | Prohibición de selección que no debe perderse al decodificar. |
| `source` | 81 | Dato de procedencia del registro; no sustituye una validación local. |

Valores `tier` observados: `regenerable` (237), `costly` (99), `userData` (45) y `never` (18). Deben distinguirse del nivel de confianza y de la elegibilidad de limpieza.

Los patrones incluyen 663 rutas relativas al home (`~/...`), 40 rutas absolutas y 122 patrones recursivos relativos (`**/...`). Un matcher correcto debe manejar esos casos de forma explícita, dentro de raíces autorizadas, con anclas de proyecto, cancelación y sin seguir symlinks. No se deben expandir los patrones recursivos por todo el disco sin límite.

## 4. Ejemplos de referencias concretas

Estos patrones se observaron en los JSON; son pistas de descubrimiento que deben verificarse, no rutas cuya existencia se haya comprobado en el Mac:

- Docker: `~/Library/Containers/com.docker.docker/Data/vms` (`docker-desktop-data`, hints.json:2551).
- OrbStack: `~/.orbstack` y datos bajo un Group Container (`orbstack-data`, hints.json:2568). No asumir que todo `~/.orbstack` es caché ni inspeccionar indiscriminadamente configuración o secretos.
- Colima/Lima: `~/.colima/_lima/*` y `~/.lima/*` (`colima-lima`, hints.json:2585).
- UTM: paquetes `.utm` bajo el contenedor de la app (`utm-vms`, hints.json:2638).
- Parallels: paquetes `.pvm` y `.macvm` (`parallels-vms`, hints.json:2649).
- VS Code, Cursor, Windsurf y familia de editores: carpetas específicas de extensiones (`vscode-family-old-extensions`, hints.json:4485; `cursor-old-extensions`, hints.json:6545; `vscode-old-extensions`, hints.json:6615; `windsurf-old-extensions`, hints.json:6671). Las reglas están marcadas solo para inventario y algunas condiciones se refieren al archivo `.obsolete`.
- SwiftPM, npm, Homebrew, pip, Gradle y Cargo: el escáner antiguo contiene rutas conocidas de caché en `DiskScanner.swift:172`, pero no aplica todo el catálogo de paquetes.
- Xcode: distinguir las cachés compartidas de DerivedData del dato por proyecto; no sumar ambas representaciones dos veces. Las reglas separan esos casos.

## 5. Lo que no debemos trasladar sin corregir

### Métricas inventadas

`Sources/LevoCore/SystemMonitor.swift:52` reparte el espacio ocupado usando porcentajes constantes (42 %, 22 %, 18 %, 8 % y 6 %). Eso no es un desglose medido.

`SystemMonitor.swift:151` inicializa la GPU al 12 % como respaldo. Si la consulta de hardware no proporciona datos, queda una cifra inventada. Brisa debe mantener «no disponible» en ese caso y conservar su monitor medido.

### Clasificación y selección demasiado amplias

`DiskScanner.swift:49` preselecciona por nivel; `Models.swift:54` usa `isSelected = true` por defecto. La selección de grupo también alterna todos sus elementos. No trasladar estos defaults: selección, elegibilidad y modo de inventario deben ser estados separados.

El escáner etiqueta simuladores como no usados y archivos como antiguos sin que todos esos juicios estén respaldados por comprobaciones equivalentes. También aplica umbrales de tamaño que hacen desaparecer elementos pequeños y no representa bien los estados de error, ausencia y análisis parcial. No hay que adoptar sus etiquetas como hechos.

### Operaciones insuficientemente protegidas

`Cleaner.swift:59` usa una lista de prefijos; el camino de limpieza no contiene las comprobaciones de identidad, symlinks, archivos abiertos y diario que requiere Brisa. Además ofrece `removeItem` (`Cleaner.swift:29`) y solicita un purge de memoria. No sustituir el motor de seguridad actual por este limpiador.

`AppUninstaller.swift:41` busca restos por nombre e identificador y preselecciona coincidencias. No demuestra pertenencia exclusiva ni seguridad de borrar cada resto. Sus rutas sirven como candidatos de inventario, no como autorización de eliminación.

La CLI antigua llama a su propio motor y no debe usarse como sustituto del IPC y confirmación compartida de Brisa. Incluso imprime un agente activo fijo en su salida textual de status; eso no es detección real.

### Interfaces reconstruidas

`scripts/decompile.py` ejecuta `nm` y `swift-demangle`: extrae símbolos. `scripts/generate_decompiled_code.py` genera propiedades y firmas de métodos sin sus cuerpos. Esto explica el contenido de `decompiled_swift/LevoHints.swift` y los otros módulos.

Sirven para identificar conceptos como matcher, guard y modelos; no se deben presentar como código fuente funcional original ni importarse como una implementación completa. No hacen falta módulos de licencias, claves, endpoints o recursos de marca ajenos para resolver las categorías.

## 6. Ruta recomendada para Antigravity

1. Leer este informe y los JSON de referencia sin ejecutar sus comandos ni scripts.
2. Mantener la identidad y el código propios de Brisa. Elaborar un catálogo de detección propio y trazable, empezando por las once categorías solicitadas, con condiciones revisadas y textos propios.
3. Diseñar un contrato común para detectores y un matcher acotado. Separar `displayCategory`, `dataKind`, `confidence`, `inventoryOnly`, `selectionAllowed` y `cleanupEligibility`.
4. Incorporar los recursos propios al target SwiftPM correspondiente; probar que se cargan en el bundle empaquetado, no solo en el checkout.
5. Implementar primero inventario real, tamaños y desgloses de VM, cachés de aplicaciones y paquetes: ahí se cubre buena parte de la información que faltaba. Mantener visibles las categorías aún no analizadas.
6. Ampliar a desarrollo, extensiones, toolchains, historial, temporales, logs, restos e instaladores. Los datos personales y de sesión se inventarían solo donde esté permitido y sin leer su contenido; su limpieza permanece bloqueada por defecto.
7. Si falta una comprobación de `smartRule`, `near`, `inside` o `notInside`, conservar inventario y deshabilitar selección/limpieza con motivo explícito. No ignorar silenciosamente el campo.
8. Resolver solapamientos por identidad, límites de directorio y precedencia de reglas específicas. Distinguir tamaño lógico, asignado y potencialmente recuperable.
9. Cualquier limpieza futura debe atravesar el motor propio, revalidación y confirmación nativa. Usar operaciones oficiales tipadas y validadas; nunca ejecutar `cleanCommand` como una cadena de shell del catálogo.
10. Probar fixtures temporales de patrones ocultos, recursión, anclas, exclusiones, solapamientos, `listOnly`, `neverTicked`, reglas no implementadas y cancelación. Verificar la app, la CLI y el bundle real.

Resultado esperado: las once categorías son accesibles y tienen estados y datos medidos; cada tamaño puede explicarse por sus elementos. El catálogo ayuda a descubrir, pero no fabrica mediciones ni concede permisos de limpieza.
