# Skylanders: Core of Light — Setup para Linux

Scripts propios de instalación, arranque y verificación local para [Skylanders: Core of Light](https://github.com/tsapZ/SkylandersCoreOfLight) en Linux x86-64 (probado en CachyOS / Arch Linux), junto con la matriz de compatibilidad contrastada con la documentación oficial de `tsapZ`.

**Release de referencia verificada:** `v0.9.0-beta.1` (`2026-12-27`, SHA-256 `44ab1f405237cd216889a088fc8582ed6e513474c8223c69a6c35a2c2cc030c6`). El tarball oficial incluye `libSDL3.so.0` y se actualiza desde el propio lanzador.

> Proyecto de comunidad no oficial. No afiliado ni respaldado por Activision, Toys for Bob, Vicarious Visions ni por `tsapZ`. Este repositorio **no incluye binarios, tarballs, juegos, ISOs, ROMs, actualizaciones de consola, BIOS, `boot9.bin` ni artwork original**: apúntalo a tus propios discos de Xbox 360 (o dumps de 3DS). El `.gitignore` funciona como lista blanca estricta para que `app/`, `isos/`, `updates/`, `3ds/` y `logs/` queden siempre fuera.

## Contenido del repositorio

| Archivo | Propósito |
|---|---|
| `install.sh` | Descarga el tarball oficial Linux x86-64 desde la API de GitHub (incluyendo *pre-releases*), verifica tamaño y SHA-256, extrae en `app/`, crea `isos/`, `updates/`, `3ds/` y `logs/`, comprueba `ldd` y opcionalmente instala el `.desktop` con `--install-desktop`. No usa `sudo`. |
| `launch-coreoflight.sh` | Lanza `app/coreoflight` desde `SCRIPT_DIR` (o `GAME_DIR`), limpiando `VK_DRIVER_FILES`, `VK_ICD_FILENAMES` y `MESA_SHADER_CACHE_DIR` solo si apuntan a `PengVIn` o `mesa-inst` para usar el Vulkan/RADV del sistema. |
| `verificar-copias.sh` | Inspecciona en modo solo lectura `isos/`, `updates/` y `3ds/` mostrando ruta relativa, extensión, tamaño y SHA-256 de cada archivo (avisa si alguna carpeta no existe o está vacía). Sin red ni modificaciones. |
| `skylanders-core-of-light.desktop.example` | Plantilla genérica de entrada de menú de aplicaciones; `install.sh --install-desktop` la adapta automáticamente con la ruta real. |
| `.gitignore` | Lista blanca estricta: solo los archivos listados aquí entran en Git. |
| `LICENSE` | Licencia MIT del código y documentación de este repositorio. |

## Uso rápido

```bash
git clone https://github.com/WolffeX-ESP/skylanders-coreoflight-linux-setup.git
cd skylanders-coreoflight-linux-setup

# Descarga el lanzador oficial, valida SHA-256, extrae en app/ y comprueba ldd
./install.sh

# Opcional: además crea el acceso directo en ~/.local/share/applications/
./install.sh --install-desktop

# Coloca tus propios volcados en isos/, updates/ o 3ds/ y revísalos (solo lectura)
./verificar-copias.sh

# Arranca Skylanders: Core of Light
./launch-coreoflight.sh
```

- **Otra carpeta de datos:** los tres scripts operan por defecto sobre su propio directorio, pero admiten `GAME_DIR=/ruta/a/tus/datos` (por ejemplo `GAME_DIR=/ruta ./install.sh --install-desktop`). También puedes copiar `launch-coreoflight.sh` y `verificar-copias.sh` directamente a tu carpeta de juego existente.
- **Repositorios `*Recomp` de `tsapZ`:** no incluyen los juegos ni hace falta clonarlos manualmente; Core of Light descarga el paquete correspondiente al configurar cada disco. `TheBiemGamer/GiantsRecomp` es un proyecto independiente ajeno a Core of Light.
- **Cooperativo online (*Play together*):** por ahora solo disponible en Windows.

## Los seis juegos (Xbox 360, recompilados nativamente)

Spyro's Adventure (2011), Giants (2012), Swap Force (2013), Trap Team (2014), SuperChargers (2015) e Imaginators (2016). Cada uno se instala desde tu propio disco de Xbox 360 (ISO o carpeta extraída; una unidad de DVD normal de PC no lee discos de Xbox 360).

### Discos, regiones y Title ID (según documentación oficial de `tsapZ`)

| Juego | Title ID | Discos aceptados (resumido) |
|---|---|---|
| Spyro's Adventure | `415608AB` | USA/Europa (En,Fr,De,Es,It,Nl,Sv,No,Da,Fi). Rusia es otra build (`0.0.0.4`), no corre por sí sola. |
| Giants | `415608DA` | Norteamericano (región libre), vendido también en Europa (12 idiomas). |
| Swap Force | `415608E9` | Europeo (En,De); también Es/It, Fr/Nl, USA/Australia (En,Fr), Latinoamérica (En,Es,Pt) — mismo código. Rusia (`0.0.0.40`) no corre. |
| Trap Team | `41560911` | Europeo (En,De); también Es/It, Fr/Nl, USA (En,Fr), Latinoamérica (En,Es,Pt) — mismo código. |
| SuperChargers | No especificado en la doc oficial | Europeo (En,De), Europeo (Es,It), Europeo (Fr,Nl), **Escandinavia (Sv,No,Da,Fi)** y USA (En,Fr). Cinco discos en total. |
| Imaginators | `41560930` | Europeo (Es,It); también Fr/Nl y USA (En,Fr) — mismo código. |

> Nota: el `Title ID` de SuperChargers no figura en `README-SuperChargersRecomp.md`. El valor `415608E9` pertenece a Swap Force y no se repite aquí.

### Title updates (disco USA únicamente)

- **Trap Team:** `trapteamrecompiled_update`, archivos `update\default.xexp` y `update\patch.iga` en una carpeta `update` junto a `rom`. Solo disco USA (documentado en `TrapTeamRecomp`).
- **SuperChargers (1.06):** `superchargersrecompiled_update`, archivos `update\default.xexp` y `update\archives\update.pak`. Solo disco USA. Añade las pistas del Racing Action Pack.
- **Imaginators (1.1.0):** `imaginatorsrecompiled_update`, añade dos niveles (Cursed Tiki Temple y Lost Imaginite Mines). La pantalla de título muestra `1.1.0`. Solo disco USA.

*(Core of Light destaca además la importación automática del paquete de actualización de consola en SuperChargers e Imaginators.)*

## Los cinco juegos de Nintendo 3DS

Spyro's Adventure, Giants, Swap Force, Trap Team y SuperChargers Racing (recompilados desde `tsapZ/3dsrecomp`; en la documentación principal aparecen indicados para Windows y se accede desde el lanzador con `3` en teclado o `R3` en mando).

- **Cartuchos aceptados:** los europeos, por ahora.
- **Dumps:** se buscan en la carpeta de Descargas (o la carpeta portable); `X` elige otra. Los juegos se instalan en una carpeta `3DS` dentro de la carpeta de juegos.
- **Formatos:** `.cci`, `.3ds`, `.cxi` (descifrados). Los dumps cifrados y los `.cia` de eShop requieren las claves de tu propia consola: `--boot9 boot9.bin` (y `--keys` / `--seeddb` según el caso).
- **`boot9.bin`:** aparece únicamente en `README-3dsrecomp.md` para descifrar dumps cifrados/`.cia`; **no** se distribuye ni se busca aquí.
- Las tablas de `nsmb2`, `metroid`, `acnl` y `tomodachi` en `README-3dsrecomp.md` son juegos de Nintendo, no Skylanders; solo aplican los formatos/requisitos y la licencia EUPL-1.2 del recompilador de 3DS.

## Requisitos del sistema (Linux x86-64)

- Procesador x86-64 con **SSE4.1** (la mayoría desde 2011).
- Controlador de gráficos con **Vulkan** (probado en CachyOS / Arch Linux con AMD Radeon RX 9070 XT — RADV GFX1201, Mesa 26.3.2-arch3.2 — y `0` librerías faltantes en `ldd`).
- Herramientas requeridas por `install.sh`: `curl`, `tar`, `python3`, `sha256sum`, `ldd` y `file` (opcional: `desktop-file-validate` para validar el `.desktop`).
- Aproximadamente 8 GB libres por juego (10 GB para SuperChargers).
- Mando (Xbox o compatible) o teclado y ratón. No hace falta Portal físico (hay portal virtual integrado).
- **Gráficos orientativos en 2560x1440:** `2x (1440p)` o `3x (4K)` a 60 FPS van holgados en una RX 9070 XT (las pruebas oficiales con una RX 6800 XT sostienen 60 FPS a `2x` en las seis entregas).

### Portal of Power físico (regla udev, opcional)

El tarball oficial incluye `app/70-portal-of-power.rules` (no se copia a este repositorio) con permisos `MODE="0660"` y `TAG+="uaccess"` para los dispositivos USB/HID del Portal of Power (vendor `1430`, productos `0150` y `1f17`: PS3, Wii, Wii U HID y Xbox 360 USB). Si conectas un portal real y tu usuario no tiene permisos, `install.sh` te imprime el comando manual para copiarla a `/etc/udev/rules.d/` y recargar `udevadm`.

## Notas de verificación

1. **SuperChargers Title ID:** no figura en `README-SuperChargersRecomp.md`; se mantiene como `"No especificado en la doc oficial"`.
2. **SuperChargers, 4 discos europeos + USA:** En/De, Es/It, Fr/Nl, Escandinavia (Sv,No,Da,Fi) y USA (En,Fr).
3. **Title updates:** Trap Team también documenta uno (solo disco USA), además de SuperChargers (1.06) e Imaginators (1.1.0), ambos solo disco USA.
4. **3DS:** cartuchos europeos por ahora; `boot9.bin` solo para descifrar dumps cifrados/`.cia`.
5. **`app/70-portal-of-power.rules`:** incluida en el tarball oficial de Core of Light, resumida aquí sin copiarla al repo.

## Licencia

MIT (ver archivo [`LICENSE`](LICENSE)) para los scripts y documentación de este repositorio. Los juegos y sus datos pertenecen a sus respectivos dueños; debes poseerlos y suministrarlos tú mismo. Skylanders es una marca de Activision.
