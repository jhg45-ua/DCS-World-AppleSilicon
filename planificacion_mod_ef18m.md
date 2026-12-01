# Planificación de Ingeniería: Módulo Autónomo EF-18M (C.15M MLU) para DCS World 2.9 en Apple Silicon

**Baseline verificado en host:** `DCS World 2.9.30.28738` (`MT`, `x86_64`) · CrossOver `26.3` (`D3DMetal` + `MetalFX` + `MSync`) · MacBook Air **Apple M4** (`4P + 6E`, **16 GB UMA**, chasis *fanless*, panel 60 Hz).

> [!IMPORTANT]
> **Viabilidad técnica demostrada empíricamente en tu botella:** El registro [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L1291-L1323) de tu sesión de vuelo del `2026-10-23` confirma que DCS `2.9.30.28738` permite instanciar una aeronave autónoma en `<SavedGames>/Mods/aircraft/` (`MissionSpawn:spawnLocalPlayer 1,FA-18E`) forzando la carga legítima del binario oficial `FA18C.dll` (`WorldPlugIns: Forced loading of F/A-18C`, `1.195s`) bajo Rosetta 2 sin bloqueos de `ED_Crypt` ni necesidad de modificar archivos en `<DCS>`.

---

## 1. Auditoría Forense de los Mods de Referencia y `dcs.log`

Antes de diseñar la arquitectura del **EF-18M**, se han auditado línea por línea los dos mods presentes en el equipo junto con la telemetría real de arranque y vuelo en [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log).

### 1.1. Mod 1: `Spanish_EF_18A_and__UFCD_beta_0-1` (Gonzalo de Santa & Jonas, 2022)

Ubicado en `~/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1` ([READ ME.txt](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/READ%20ME.txt)). Es un mod híbrido de la era DCS 2.7 dividido en dos partes:

1. **Geometría 3D en `Mods/Tech`:** [entry.lua](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/entry.lua) y [MUFC.lua](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/MUFC.lua#L1-L29) declaran un contenedor falso (`CLSID = "{MUFC}"`, `Weight = 0`, `Cx_pil = 0`) que carga la malla [MUFC.EDM](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/Shapes/MUFC.EDM) frente al panel frontal del Hornet.
2. **Inyección obsoleta en raíz `<DCS>`:** [FA-18C.lua](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Root%20Installation/CoreMods/aircraft/FA-18C/FA-18C.lua#L228-L232) sobrescribe la tabla del Hornet oficial e inyecta `{ CLSID = "{MUFC}", attach_point_position = {4.155, 1.586, 0.0}, arg_value = 1 }` en la estación central (`Pylon 5`).

**Diagnóstico de ingeniería (qué aprovechar y qué descartar):**
* **Dato de oro recuperado:** El vector de traslación exacto desde el conector `Pylon5` hasta el bastidor del UFC en cabina: **`attach_point_position = {4.155, 1.586, 0.0}`**, junto con el modelo 3D [MUFC.EDM](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/Shapes/MUFC.EDM).
* **Defecto crítico 1 — Ruptura de DCS 2.9 e Integrity Check (IC):** En DCS `2.9.30`, Eagle Dynamics separó el Lot 20 en [FA-18C_hornet.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/CoreMods/aircraft/FA-18C/FA-18C_hornet.lua) dejando utilidades globales de *datalink* (`is_letter`, `fillSTNByZero`) en `CoreMods/aircraft/FA-18C/FA-18C.lua`. Sobrescribir ese archivo hoy rompe el módulo oficial y el IC multijugador.
* **Defecto crítico 2 — Secuestro de la estación central (Pilón 5):** Al montar el `{MUFC}` en la estación 5, el avión perdía la capacidad de cargar el depósito ventral `FPU-8A` o el barquilla `AN/AAQ-28 LITENING` (configuración estándar del Ala 12 y Ala 15).
* **Defecto crítico 3 — Pantalla estática ("muerta"):** Solo superpone la carcasa 3D; no reubica los `ceStringPoly` de `UFC_main_page.lua`, por lo que los dígitos del *scratchpad*, canales de radio y menús quedan ocultos detrás del `MUFC.EDM` o desalineados.
* **Defecto crítico 4 — Penalización severa de UMA en Apple Silicon:** La carpeta `Textures/` contiene **29 texturas `.png` sin comprimir** (incluyendo mapas normales `*_NRM.png` y `*_RoughMet.png`, además de un archivo residual `Rouughhmets.rar`) y solo 3 `.dds`. En la GPU integrada del **Apple M4 (TBDR, 16 GB UMA)**, las texturas `.png` carecen de cadena de *mipmaps* precalculada y se expanden a RGBA8888 sin compresión por bloques en memoria unificada, desperdiciando ancho de banda de *tile memory* y presupuesto de VRAM/UMA.

---

### 1.2. Mod 2: `CJS Super Hornet Mod v2.4` (`2.4.5.260726`)

Instalado en `<SavedGames>/Mods/aircraft/` y dividido en **Core Module** ([entry.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/entry.lua)) y **Player Module** ([entry.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/entry.lua)). Representa el estado del arte comunitario en reutilización de `FA18C.dll`, pero el análisis cruzado con tu [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log) revela tanto patrones excelentes como fallos en tiempo de ejecución que debemos evitar en el **EF-18M**.

| Patrón / Hallazgo en CJS v2.4.5 | Archivo Verificado | Diagnóstico Técnico (`dcs.log` & Código) | Decisión Arquitectónica para **EF-18M** |
|---|---|---|---|
| **Separación `Core` + `Player`** | [Core/entry.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/entry.lua#L1-L134) / [Player/entry.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/entry.lua#L93-L131) | Permite que IA/multijugador vean el avión y sus armas sin poseer el módulo de pago, mientras `Player` exige `rules = {["F/A-18C"] = {required = true}}` e invoca `make_flyable`. | **Adoptar** (`EF-18M Core` + `EF-18M Player`). |
| **Enlace de sonidos y aviónica vía `username`** | [FA-18EFG_AIRCRAFT_DATA.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/Entry/FA-18EFG_AIRCRAFT_DATA.lua#L1013-L1016) | Mantener `shape_table_data[1].username = "FA-18C_hornet"` mientras `Name = "EF-18M"` conserva sonidos nativos, animaciones y enlaces de aviónica C++. | **Adoptar** exactamente este mecanismo. |
| **Perfil `InputProfiles` aislado** | [Player/entry.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/entry.lua#L57-L60) | Reutilizar el perfil `FA-18C_hornet` corrompe los `.diff.lua` de controles del Hornet oficial. | **Adoptar** perfil dedicado `Input/EF-18M/`. |
| **Estación auxiliar interna `pylon(10, 2, ...)`** | [FA-18EFG_AIRCRAFT_DATA.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/Entry/FA-18EFG_AIRCRAFT_DATA.lua#L1487-L1495) | El SMS C++ (`AYK-22`) solo inspecciona estaciones `1..9`; la estación `10` (`connector = "disable"`, elementos anclados a `"Pylon5"` con *offset*) no interfiere con el pilón ventral. | **Adoptar para montar el `MUFC.EDM`**, liberando el Pilón 5 para `LITENING` o `FPU-8A`. |
| **Proyección UFCD viva en `UFC_main_page.lua`** | [UFC_main_page.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/UFC/indicator/UFC_main_page.lua#L1-L120) | Adelanta el plano Z (`option_display_pos_z = -0.0040`) y dibuja marcos táctiles con `ceStringPoly` conectados a controladores C++ (`OptionDisplay1..5`, `ScratchPadStringDisplay`, `CommChannel`). | **Adoptar y adaptar al layout español MUFC de Tecnobit**. |
| **Dispositivos Lua propios (`ID >= 73`)** | [devices.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/devices.lua#L95-L118) / [OFP28E.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/CJS%20Addon%20Systems/OFP28E/OFP28E.lua) / [Pods.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/CJS%20Addon%20Systems/PODS/Pods.lua) | Usa `avLuaDevice` y `avSimpleWeaponSystem` (`get_station_info(i)`) para leer los `CLSID` cargados en cada pilón y publicar `get_param_handle(...)` hacia HUD/DDIs. | **Adoptar** para `OFP_09E_CLAEX` y `EF18M_STORES_HELPER`, pero **reduciendo la frecuencia de muestreo**. |
| **Error 1: Copia estática de `Cockpit/Scripts/` (*Version Drift*)** | [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L1307) | CJS copió la carpeta `Cockpit/Scripts` de DCS `2.9.28`; en `2.9.30` ED añadió `HSI_DATA_GPS.lua`, disparando `ERROR COCKPITBASE: ... HSI_DATA_GPS.lua: no file`. | **Corregir:** Usar **delegación diferencial dinámica** hacia `lfs.currentdir().."Mods/aircraft/FA-18C/Cockpit/Scripts/"` para todo archivo no modificado. |
| **Error 2: Bucle Lua a 800 Hz bajo Rosetta 2** | [Pods.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/CJS%20Addon%20Systems/PODS/Pods.lua#L7) | `update_time_step = 0.00125` ejecuta Lua **800 veces/s** solo para consultar qué armas cuelgan de los pilones, consumiendo ciclos del hilo principal en P-core traducido por Rosetta 2. | **Corregir:** Muestrear pilones a **10 Hz (`0.10 s`)** y simbología OFP a **20–50 Hz (`0.05`–`0.02 s`)**, alineado con `SMS.lua` oficial (`0.02 s`). |
| **Error 3: Más de 150 errores `wInfo: negative drag/weight`** | [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L257-L441) | Restar masas de adaptadores genera `Weight < Weight_Empty` o `Cx_pil < 0` en `FA-18EFG_A2G_WEAPONS_V2.lua`. | **Corregir:** Test unitario automático en Python validando `Weight > Weight_Empty >= 0` y `Cx_pil >= 0` en todo `CLSID`. |
| **Error 4: `Corrupt damage model` y `mount_vfs_sound_path`** | [dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L70) / [L1061-L1069](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L1061-L1069) | Celdas de daño inexistentes (`COCKPIT_ECHO_SPINE`) y llamada obsoleta a `mount_vfs_sound_path()`. | **Corregir:** Reutilizar la malla externa `fa-18c` y las tablas `Damage`/`DamageParts` exactas de [FA-18C_hornet.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/CoreMods/aircraft/FA-18C/FA-18C_hornet.lua). |

---

## 2. Arquitectura Objetivo del Módulo Autónomo `EF-18M`

El mod se alojará íntegramente en `<SavedGames>/Mods/aircraft/` (con código fuente versionado en este repositorio bajo `/Users/julianhinojosagil/Documents/Dev/DCS-World-AppleSilicon/mods/` y despliegue por script o *symlink*), garantizando **cero modificaciones** sobre `<DCS>`.

```mermaid
flowchart TD
    subgraph StockDCS["DCS World 2.9.30.28738 (Solo Lectura)"]
        DLL["FA18C.dll (EFM C++ + Radar APG-73 + FCS + SMS AYK-22)"]
        StockCPT["Mods/aircraft/FA-18C/Cockpit/Scripts (Delegacion dinamica)"]
        StockEDM["CoreMods/aircraft/FA-18C/Shapes (fa-18c.edm + Cockpit_F-18C.edm)"]
    end

    subgraph SavedGames["Saved Games/DCS/Mods/aircraft (Autonomo)"]
        subgraph CoreMod["EF-18M Core Module (IA + MP + Armamento)"]
            AcftDef["EF-18M.lua (add_aircraft: C.15M, Pais Espana, Indicativos Ala 12/15/46)"]
            Pylon10["Estacion 10 Auxiliar INT (MUFC.EDM en offset 4.155, 1.586, 0.0)"]
            SpWeapons["EF18M_Weapons.lua (IRIS-T, TAURUS KEPD 350, GBU-48, BR-250/500)"]
            DDSAssets["Textures/*.dds (BC7 / BC3 / BC5 con Mipmaps para 16 GB UMA)"]
        end

        subgraph PlayerMod["EF-18M Player Module (Cabina Propia + Sistemas CLAEX)"]
            EntryP["entry.lua (make_flyable 'EF-18M' + Input/EF-18M aislado)"]
            DiffCPT["Cockpit/Scripts (Solo overrides diferenciales)"]
            MUFCInd["UFC/indicator/UFC_main_page.lua (Layout Tecnobit MUFC activo)"]
            CLAEX["Systems/OFP_09E_CLAEX.lua (avLuaDevice @ 20 Hz + Stores @ 10 Hz)"]
            CPTLiv["Liveries/Cockpit_F-18C/EF-18M (Texturas cabina MLU + MHDD)"]
        end
    end

    EntryP -->|"rules required"| DLL
    EntryP -->|"rules required"| CoreMod
    DiffCPT -->|"dofile fallback"| StockCPT
    AcftDef --> StockEDM
    Pylon10 --> DDSAssets
    CLAEX -->|"get_station_info & param_handles"| MUFCInd
```

### 2.1. Identidad del Avión y Fidelidad al Ejército del Aire y del Espacio (`EF-18M Core`)

1. **Definición de unidad independiente (`Name = "EF-18M"`):**
   * `DisplayName = _("EF-18M Hornet (C.15M MLU)")`, `DisplayNameShort = _("EF-18M")`.
   * Países operadores por defecto: `Countries = {"Spain", "Combined Joint Task Forces Blue"}`.
   * **Compatibilidad nativa con libreas existentes:** Configurando `livery_entry = "EF-18M"` con nuestras propias libreas del **Ala 12 (Torrejón, `12-xx`)**, **Ala 15 (Zaragoza, `15-xx`)** y **Ala 46 (Gando, `46-xx` — histórico CX/M)** — o añadiendo un *mount* opcional compatible con el esquema UV de `FA-18C_hornet` para aprovechar de inmediato cualquier skin española de la comunidad tras verificar su compresión `.dds`.
2. **Propiedades específicas en el Editor de Misiones (`AddPropAircraft`):**
   * Basado en [AddProp.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/CoreMods/aircraft/FA-18C/Datalinks/AddProp.lua) y [FA-18C_hornet.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/CoreMods/aircraft/FA-18C/FA-18C_hornet.lua#L430-L520):
     * Selector de unidad (`Ala 12 - Torrejón`, `Ala 15 - Zaragoza`, `CLAEX - Ensayos en Vuelo`) que preconfigura canales de radio UHF/VHF (`ARC-210`), `STN` de **Link-16 (MIDS)** e indicativo táctico.
     * Interruptor `instalar MUFC Tecnobit` (activo por defecto en la estación interna 10, desactivable para comparar A/B con cabina legacy EF-18A+).
     * Configuración de casco (`JHMCS` / `NVG` / `Visor`) y barrido del cañón `M61A1`.

### 2.2. Cabina Independiente con Delegación Diferencial y MUFC Vivo (`EF-18M Player`)

En lugar de copiar los cientos de scripts de `FA-18C/Cockpit/Scripts/` como hace CJS (lo que causó la rotura de `HSI_DATA_GPS.lua` en tu `dcs.log`), implementaremos un **cargador diferencial**:

* **`Cockpit/Scripts/ef18m_paths.lua`:** Resuelve `ED_FA18C_CPT = lfs.currentdir() .. "Mods/aircraft/FA-18C/Cockpit/Scripts/"`.
* **[device_init.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/Mods/aircraft/FA-18C/Cockpit/Scripts/device_init.lua):** Carga primero la definición oficial de Eagle Dynamics mediante `dofile(ED_FA18C_CPT .. "device_init.lua")` y, acto seguido, **parchea en memoria** únicamente las tablas necesarias:
  1. Sustituye la ruta del indicador `ccIndicator` del UFC (`indicators[#indicators]`) para que apunte a nuestro `UFC/indicator/UFC_init.lua`.
  2. Registra dispositivos Lua exclusivos del EF-18M a partir del **ID `73`** (respetando los `71` dispositivos de stock verificados en [devices.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/Mods/aircraft/FA-18C/Cockpit/Scripts/devices.lua) más margen de seguridad para futuras actualizaciones de ED):
     * `devices.EF18M_STORES = 75` (`"avSimpleWeaponSystem"` a `0.10 s` / 10 Hz): lee `get_station_info(0..8)` para saber exactamente cuándo un pilón monta un `CLSID` español (`{EF18M_IRIS_T}`, `{EF18M_TAURUS}`, `{EF18M_BR250}`, etc.) aunque internamente el proxy C++ reporte `AIM-9X` o `AGM-154C`.
     * `devices.EF18M_CLAEX_OFP = 76` (`"avLuaDevice"` a `0.05 s` / 20 Hz): publica *parameter handles* (`EF18M_OFP_VER = "OFP-09E CLAEX"`, nombres reales del armamento español para sobreescribir las etiquetas de la página `STORES` de los DDI, cronómetro/combustible métrico opcional y simbología `INDRA ALR-400`).
  3. Inyecta una subpágina superpuesta en las pantallas `MDI_left`, `MDI_right` y `AMPCD` para traducir en tiempo real la etiqueta `"9X"` → `"IRIS"` o `"JSOW"` / `"SLMR"` → `"TAUR"` en la página `SMS/STORES` cuando `EF18M_STORES` detecta el `CLSID` español en esa estación.
* **Integración híbrida del MUFC de Tecnobit:**
  1. **Capa física 3D:** [MUFC.EDM](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/Shapes/MUFC.EDM) cargado por defecto en la **Estación 10 (`INT`)** anclado a `Pylon5` con `attach_point_position = {4.155, 1.586, 0.0}` (`Weight = 0`, `Cx_pil = 0`). *(Nota de verificación: en Fase 2 inspeccionaremos `MUFC.EDM` en `<DCS>/bin/ModelViewer2.exe` para inventariar todos sus materiales, UVs y posibles argumentos de animación).*
  2. **Capa optrónica activa (`UFC_main_page.lua`):** Siguiendo la técnica probada en [UFC_main_page.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Player%20Module/Cockpit/Scripts/UFC/indicator/UFC_main_page.lua) de CJS, proyectaremos los `ceStringPoly` de `ScratchPad`, `OptionDisplay1..5` y `Comm1/Comm2` sobre el cristal del `MUFC.EDM`, añadiendo la estética matricial LCD a color/ámbar-verde característica del **MUFC de Tecnobit** mientras conservamos los *clickables* de [clickabledata.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/Program%20Files/Eagle%20Dynamics/DCS%20World/Mods/aircraft/FA-18C/Cockpit/Scripts/clickabledata.lua).

---

### 2.3. Matriz de Armamento Español Propio (`EF-18M Weapons`)

El ordenador de armamento C++ (`AYK-22` dentro de `FA18C.dll`) valida el armamento guiado comprobando el `wsTypeOfWeapon` (o el `CLSID` exacto en el caso de barquillas como `LITENING`). Aplicando el patrón **Proxy de Jugador + Nativo IA** verificado en [FA-18EFG_ORDINANCE_TABLES_V2.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/Entry/FA-18EFG_ORDINANCE_TABLES_V2.lua) y **CLSID Swap** verificado en [FA-18EFG_HARDPOINTS_V2.lua](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Mods/aircraft/CJS%20Super%20Hornet%20Mod%20v2.4%20Core%20Module/Entry/FA-18EFG_HARDPOINTS_V2.lua#L1095), nuestro **EF-18M** dispondrá del panoplia real del Ejército del Aire y del Espacio **100% disparable y guiable desde cabina**:

| Armamento Real EF-18M (EdAE) | Estaciones Reales | `wsTypeOfWeapon` Proxy (`AYK-22` C++) | Comportamiento en Simulación y Simbología DDI (`CLAEX_OFP`) | Modelo 3D `.EDM` |
|---|---|---|---|---|
| **Diehl IRIS-T** (Corto alcance IR TVC + HOBS) | `1, 2, 8, 9` (raíles LAU-127 / LAU-7) | `weapons.missiles.AIM_9X` | Enganche *High Off-Boresight* con casco **JHMCS**, tono SEAM, vectorización TVC; etiqueta DDI remapeada a **`IRIS`**. | Malla `IRIS-T` propia / libre de derechos *(Fase 3; fallback inicial `aim-9x` retexturizado)*. |
| **TAURUS KEPD 350** (Misil de crucero *stand-off* 500 km, ojiva MEPHISTO) | `3, 7` (pilones interiores reforzados) | **Modo Propulsado:** `weapons.missiles.AGM_84H` (`SLAM-ER`)<br>**Modo Planeo Autónoma BROACH:** `weapons.missiles.AGM_154C` (`JSOW-C`) | Programación completa de *Pre-Planned (PP1–PP6)* y *TOO* por coordenadas INS/GPS en DDI, perfil *sea-skimming* / baja cota; etiqueta DDI **`TAUR`**. | Malla `KEPD-350` *(Fase 3; verificar masa `1400 kg` y `Cx_pil > 0`)*. |
| **GBU-48 Enhanced Paveway II** (Dual Láser + GPS/INS, 1000 lb / Mk-83) | `2, 3, 7, 8` | `weapons.bombs.GBU_16` (modo Láser) / `weapons.bombs.GBU_32_V_2B` (modo JDAM GPS) | Designación láser vía `LITENING` o coordenadas GPS; etiqueta DDI **`GB48`**. | `gbu-16` de stock con librea térmica gris OTAN/EdAE. |
| **BPG-2000 / GBU-24 Paveway III** (Penetrador 2000 lb) | `3, 7` | `weapons.bombs.GBU_24` | Simbología nativa Paveway III en HUD/HSI; etiqueta DDI **`BPG2`**. | `gbu-24` de stock. |
| **EXPAL BR-250 / BR-500** y **BRP-250** (Frenada) | `2, 3, 5, 7, 8` (simple y `BRU-33` doble) | `weapons.bombs.Mk_82`, `Mk_83`, `MK_82SNAKEYE` | Cálculo balístico CCIP / AUTO exacto en `FA18C.dll`; etiquetas DDI **`BR25`**, **`BR50`**, **`BRP2`**. | `mk-82` / `mk-83` / `mk-82_snakeye` con bandas españolas. |
| **AN/AAQ-28(V)4 LITENING** & **AN/ASQ-228 ATFLIR** | **`5` (Ventral)** y **`4` (Cheek)** | `CLSID` oficial directo (`{A111396E-...}`) | **Disponible en Estación 5** gracias a mover el `MUFC` a la Estación 10 `INT`. Vídeo FLIR/CCD e iluminación láser nativos. | Stock ED. |
| **AIM-120B / AIM-120C-5 AMRAAM** & **AGM-88C HARM** & **AGM-65G/E Maverick** | Estándar C.15M | Stock `FA-18C` | Integración 100% nativa radar `APG-73` / `TWS` / `TOO`. | Stock ED. |

> [!WARNING]
> **Regla estricta de integridad física en tablas de armamento:** Todo `declare_loadout` definido en `EF18M_Weapons.lua` debe cumplir `Weight >= Weight_Empty > 0` y `Cx_pil >= 0.0001` (excepto el elemento interno `{EF18M_MUFC}` donde `Weight = 0` y `Cx_pil = 0`). Nunca deben restarse masas negativas que reproduzcan los más de 150 errores `ERROR wInfo: negative drag/weight of payload` observados en CJS v2.4.5 ([dcs.log](file:///Users/julianhinojosagil/Library/Application%20Support/CrossOver/Bottles/DCS%20World%20Clean/drive_c/users/crossover/Saved%20Games/DCS/Logs/dcs.log#L257-L441)).

---

## 3. Hoja de Ruta de Desarrollo por Fases (Roadmap)

```mermaid
flowchart LR
    F0["Fase 0: Higiene M4 y Esqueleto Autonomo"] --> F1["Fase 1: Saneado DDS y MUFC 3D en Estacion 10"]
    F1 --> F2["Fase 2: Cabina Diferencial y MUFC Activo"]
    F2 --> F3["Fase 3: Armamento Espanol (IRIS-T, TAURUS, EXPAL)"]
    F3 --> F4["Fase 4: Avionica CLAEX OFP-09E y Libreas EdAE"]
    F4 --> F5["Fase 5: Benchmark Empirico L2+L3 en Apple M4"]
```

### Fase 0 — Higiene del Entorno M4 y Esqueleto Autónomo (`EF-18M Core` + `EF-18M Player`)
* **Objetivo:** Lograr que el **EF-18M (C.15M)** aparezca como avión independiente bajo **España** en el Editor de Misiones, vuele con el EFM oficial `FA18C.dll`, tenga su propio perfil de controles `Input/EF-18M` y arranque con **cero errores** en `dcs.log`.
* **Tareas técnicas:**
  1. Ajustar previamente en `<SavedGames>/Config/options.lua` (con DCS cerrado, según [AGENTS.md](file:///Users/julianhinojosagil/Documents/Dev/DCS-World-AppleSilicon/AGENTS.md#L455-L471)) `["maxFPS"] = 60` y `["preloadRadius"] = 40000` (actualmente en `300` y `150000` según `dcs.log:152,165`) para establecer un *baseline* térmico y de UMA limpio.
  2. Crear en el workspace `/Users/julianhinojosagil/Documents/Dev/DCS-World-AppleSilicon/mods/` los dos paquetes:
     * `EF-18M Core Module/` (`entry.lua`, `Entry/EF-18M.lua`, `Entry/Views.lua`).
     * `EF-18M Player Module/` (`entry.lua`, `FM/config.lua`, `Cockpit/Scripts/device_init.lua` con delegación dinámica a `<DCS>`, `Input/EF-18M/`).
  3. Crear un script `tools/deploy_ef18m.py` (con tests en `tests/`) que valide sintaxis/masas y sincronice los módulos hacia `<SavedGames>/Mods/aircraft/`.
* **Criterio de salida:** Spawn en frío y en vuelo del `EF-18M`, `Forced loading of F/A-18C` confirmado en `dcs.log`, controles HOTAS independientes funcionando y `0` líneas `ERROR` atribuibles al mod.

### Fase 1 — Conversión de Texturas a `.DDS` (BC7/BC3/BC5) e Integración 3D del `MUFC` sin perder el Pilón 5
* **Objetivo:** Incorporar el modelo [MUFC.EDM](file:///Users/julianhinojosagil/Downloads/Spanish_EF_18A_and__UFCD_beta_0-1/Saved%20Games/Mods/Tech/Spanish%20F18%20UFCD/Shapes/MUFC.EDM) dentro de la cabina del `EF-18M` optimizando su huella de memoria para los 16 GB de UMA del Apple M4.
* **Tareas técnicas:**
  1. Auditar las 29 texturas `.png` de `Spanish_EF_18A_and__UFCD_beta_0-1/Saved Games/Mods/Tech/Spanish F18 UFCD/Textures/`, eliminar archivos basura (`Rouughhmets.rar`) y convertirlas a **`.DDS` comprimidos por bloques con cadena completa de *mipmaps*** (`BC7`/`BC3` para *Albedo* y *RoughMet*, `BC5`/`BC3` para *Normal Maps*; prohibido `24bpp 8:8:8` para evitar la reprocesación síncrona en CPU vista en `dcs.log:829`).
  2. Inspeccionar `MUFC.EDM` en `<DCS>/bin/ModelViewer2.exe` bajo CrossOver para documentar nombres exactos de materiales y conectores.
  3. Declarar `pylon(10, 2, -1.0, 0.0, 0.0, { use_full_connector_position = true, connector = "disable", DisplayName = _("MLU") }, EF18M_INTERNAL, 10)` con `{ CLSID = "{EF18M_MUFC}", connector = "Pylon5", attach_point_position = {4.155, 1.586, 0.0} }` precargado por defecto en los *loadouts* del EF-18M.
* **Criterio de salida:** El piloto ve el `MUFC` perfectamente encajado en cabina mientras lleva simultáneamente un `AN/AAQ-28 LITENING` o un tanque `FPU-8A` en el Pilón 5 ventral, sin avisos `Need to reprocess [DDS]` en `dcs.log`.

### Fase 2 — Cabina Propia Diferencial y Pantalla Activa del MUFC de Tecnobit
* **Objetivo:** Convertir el `MUFC` estático en un panel funcional con simbología viva en tiempo real y estética de cabina modernizada MLU.
* **Tareas técnicas:**
  1. Crear `Cockpit/Scripts/UFC/indicator/UFC_init.lua`, `UFC_definitions.lua` y `UFC_main_page.lua` propios del `EF-18M`, proyectando en el plano Z frontal del `MUFC` (`~ -0.0040 m`, ajustable milimétricamente en vuelo) los controladores nativos C++: `ScratchPadStringDisplay`, `ScratchPadNumberDisplay`, `OptionDisplay1..5`, `Comm1` y `Comm2`.
  2. Diseñar el marco gráfico matricial del **Tecnobit MUFC** (etiquetas fijas de menú principal, estado IFF/AIFF CIT-25A, cajas de selección táctil/OSB y tipografía de alto contraste).
  3. Añadir `Liveries/Cockpit_F-18C/EF-18M/description.lua` adaptando los materiales verificados (`f18c_cpt03-instr`, `f18c_mdi_l`, `f18c_mdi_r`, `f18c_cpt-displayglass`) para reflejar los marcos y pantallas a color **MHDD** de la MLU española.
* **Criterio de salida:** Cambio de frecuencias de radio, introducción de coordenadas *waypoint*/armamento en el *scratchpad*, selección de modos A/A y A/G e iluminación nocturna NVG operativos sobre el nuevo MUFC.

### Fase 3 — Panoplia de Armamento Español (`IRIS-T`, `TAURUS KEPD 350`, `GBU-48`, `EXPAL`)
* **Objetivo:** Dotar al `EF-18M` de su armamento exclusivo en `Entry/EF18M_Weapons.lua` y `Entry/EF18M_Hardpoints.lua`.
* **Tareas técnicas:**
  1. Implementar los `declare_loadout` *Player-Proxy* y *AI* para **IRIS-T** (simple en puntas de plano `1/9` y simple/doble en `2/8`), **TAURUS KEPD 350** (`3/7`), **GBU-48** (`2/3/7/8`), **BPG-2000** (`3/7`) y familia **EXPAL BR-250 / BR-500 / BRP-250**.
  2. Configurar tablas `forbidden` realistas (p. ej., incompatibilidad geométrica entre `TAURUS` y ciertas cargas adyacentes o límites de asimetría).
  3. Integrar mallas 3D `.edm` optimizadas (con LODs y texturas `.dds` BC7) o *placeholders* validados mientras se modelan/incorporan mallas dedicadas con licencia abierta.
* **Criterio de salida:** Lanzamiento exitoso por el jugador de `IRIS-T` con designación JHMCS, lanzamiento autónomo *Pre-Planned / TOO* de `TAURUS KEPD 350` y suelta CCIP/AUTO/Láser de `GBU-48` y `BR-250/500`.

### Fase 4 — Sistemas `OFP-09E CLAEX`, Simbología `ALR-400` y Ecosistema EdAE
* **Objetivo:** Añadir la capa de software nacional desarrollada por el **CLAEX** que distingue al EF-18M de un F/A-18C USN.
* **Tareas técnicas:**
  1. Implementar `EF18M_STORES` (`avSimpleWeaponSystem`, `dt = 0.10 s`) + `OFP_09E_CLAEX` (`avLuaDevice`, `dt = 0.05 s`).
  2. Superponer en la página `SMS / STORES` y en el `HUD` los acrónimos españoles reales (`IRIS`, `TAUR`, `GB48`, `BR25`, `BR50`) cuando se selecciona la estación correspondiente, más la página de estado `SUPT -> OFP-09E CLAEX` con telemetría adicional (TAS, G-load, peso bruto y combustible en kg/lb seleccionable).
  3. Personalizar la estética visual del avisador radar hacia el **INDRA ALR-400** en pantalla DDI/Azimuth Indicator y añadir presintonías de radio, paquetes de libreas **Ala 12 / Ala 15 / Ala 46** y misiones de prueba (`.miz`) en Torrejón/Zaragoza (o mapa disponible en tu instalación).

### Fase 5 — Certificación Empírica en Apple Silicon M4 (Niveles L0, L2 y L3)
* **Objetivo:** Demostrar cuantitativamente que el `EF-18M` mantiene el mismo *frametime* P99 y presupuesto de memoria que el `FA-18C` oficial en tu MacBook Air M4 sin *throttling* prematuro ni compresión/swap en UMA.

---

## 4. Restricciones de Hardware Apple M4 y Protocolo de Validación (`AGENTS.md` §3)

Dado que el host objetivo es un **MacBook Air M4 sin ventilador (`fanless`) con 16 GB de UMA y panel fijo a 60 Hz**, cada fase del desarrollo se someterá a las siguientes reglas de diseño y medición:

1. **Presupuesto de CPU bajo Rosetta 2 (`render cores {0..3}`, `common cores {4..8}`):**
   * Prohibido crear bucles `update()` por encima de **50 Hz (`0.02 s`)**. La suma de `EF18M_STORES` (`10 Hz`) + `OFP_09E_CLAEX` (`20 Hz`) supone **30 llamadas Lua/s** frente a las **>960 llamadas Lua/s** de CJS (`Pods.lua` a `800 Hz` + `OFP28E` a `166 Hz`), reduciendo en un **~97%** la sobrecarga de *marshalling* Lua↔C++ en el núcleo P principal.
   * El modelo `MUFC.EDM` y las armas personalizadas deben minimizar el número de sub-mallas y materiales para no incrementar los *draw calls* Direct3D 11 traducidos por D3DMetal.
2. **Presupuesto de Memoria Unificada (`footprint <= 10.0 GB`, `Swapouts = 0`):**
   * Ninguna textura `.png`, `.tga` ni `.dds` de 24 bits (`8:8:8`) entrará en el repositorio. Todas las texturas de cabina y libreas usarán `BC1`/`BC3`/`BC5`/`BC7` con *mipmaps*, limitando las texturas del `MUFC` a `2048×2048` (paneles principales) y `512×512` / `1024×1024` (botoneras secundarias).
3. **Experimento A/B Reproducible (Nivel L2 `hud.log` + Nivel L3 `powermetrics` / `vm_stat`):**
   * **Workload determinista:** Track `.trk` fijo de **180 s** en vista de cabina `F1` bloqueada (comparando `FA-18C_hornet` oficial vs `EF-18M` con `MUFC` + carga completa de `IRIS-T` y `TAURUS`), descartando siempre la primera pasada de calentamiento de shaders (`fxo` / `metashaders2`) y ejecutando $\ge 3$ pasadas válidas por configuración en ventana **Burst (`0–3 min`, presión térmica `Nominal`)** y validación final en **Thermal-Soak (`>12 min`)**.
   * **Regla de aceptación (§3.7):** El `EF-18M` se certifica si la variación del **P99 *frametime*** respecto al `FA-18C` de stock permanece dentro de la dispersión `min–max` del *baseline* (objetivo clavado en `16.67 ms` a `60 FPS`), el incremento de `peakProcMem` es `< 250 MB` (`footprint < 10.0 GB`) y el delta de `Swapouts` / `Pageouts` en `vm_stat` es estrictamente **`0`**.
