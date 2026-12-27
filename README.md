# Skylanders: Core of Light — Setup para Linux

Scripts propios, instalador reproducible y documentación corregida con datos
verificados a partir de los README locales de `logs/` (solo lectura, sin copiar
datos de juego ni binarios).

**Versión del juego instalada:** `v0.9.0-beta.1` (en la carpeta de juego instalada, fuera de este repositorio).

> Proyecto de fan no oficial. No afiliado con ni respaldado por Activision, Toys for Bob ni Vicarious Visions. Este repositorio **no incluye datos de juego, ni artwork original**: apuntalo a tus propios discos de Xbox 360 (o dumps de 3DS). Todo lo que no está listado en `.gitignore` queda excluido del repositorio.

## ¿Qué hay en este repositorio

| Archivo | Propósito |
|---|---|
| `install.sh` | Instalador reproducible: rutas dinámicas, detecta el directorio del juego, instala el archivo desktop y la regla udev del portal. Valida solo con `bash -n install.sh`. |
| `launch-coreoflight.sh` | Lanza el launcher/juegos con rutas relativas al script. |
| `verificar-copias.sh` | Comprueba que las copias necesarias (discos/ISOs, dumps, saves) estén presentes antes de jugar. |
| `skylanders-core-of-light.desktop.example` | Ejemplo de entrada de menú de aplicaciones (no se instala tal cual, es una plantilla). |
| `.gitignore` | Lista blanca estricta: solo los archivos anteriores entran al repositorio. |

## Los seis juegos (Xbox 360, recompilados nativamente)

Spyro's Adventure (2011), Giants (2012), Swap Force (2013), Trap Team (2014),
SuperChargers (2015) e Imaginators (2016). Cada uno se instala desde tu propio
disco de Xbox 360 (ISO o carpeta extraída; una unidad de PC no lee los discos de
Xbox 360).

### Discos, regiones y Title ID (verificados en `logs/`)

| Juego | Title ID | Discos aceptados (resumido) |
|---|---|---|
| Spyro's Adventure | `415608AB` | USA/Europa (En,Fr,De,Es,It,Nl,Sv,No,Da,Fi). Rusia es otra build (0.0.0.4), no corre por sí sola. |
| Giants | `415608DA` | Norteamericano (región libre), vendido también en Europa (12 idiomas). |
| Swap Force | `415608E9` | Europeo (En,De); también Es/It, Fr/Nl, USA/Australia (En,Fr), Latinoamérica (En,Es,Pt) — mismo código. Rusia (0.0.0.40) no corre. |
| Trap Team | `41560911` | Europeo (En,De); también Es/It, Fr/Nl, USA (En,Fr), Latinoamérica (En,Es,Pt) — mismo código. |
| SuperChargers | No especificado en la doc local | Europeo (En,De), Europeo (Es,It), Europeo (Fr,Nl), **Escandinavia (Sv,No,Da,Fi)** y USA (En,Fr). Cinco discos en total. |
| Imaginators | `41560930` | Europeo (Es,It); también Fr/Nl y USA (En,Fr) — mismo código. |

> Nota: el `Title ID` de SuperChargers **no aparece** en `README-SuperChargersRecomp.md`. El valor `415608E9` pertenece a Swap Force y **no** se repite aquí.

### Title updates (disco USA únicamente)

Conforme a `logs/README-*.md`, los tres juegos con title update documentado son:

- **Trap Team:** `trapteamrecompiled_update`, archivos `update\default.xexp` y `update\patch.iga` en una carpeta `update` junto a `rom`. Solo disco USA.
- **SuperChargers (1.06):** `superchargersrecompiled_update`, archivos `update\default.xexp` y `update\archives\update.pak`. Solo disco USA. Añade los tracks del Racing Action Pack.
- **Imaginators (1.1.0):** `imaginatorsrecompiled_update`, añade dos niveles (Cursed Tiki Temple y Lost Imaginite Mines). La pantalla de título muestra `1.1.0`. Solo disco USA.

## Los cinco juegos de Nintendo 3DS

Spyro's Adventure, Giants, Swap Force, Trap Team y SuperChargers Racing (recompilados para Windows, desde `tsapZ/3dsrecomp`).

- **Cartuchos aceptados:** los europeos, por ahora.
- **Dumps:** se buscan en la carpeta de Descargas (o la carpeta portable); `X` elige otra. Los juegos se instalan en una carpeta `3DS` dentro de la carpeta de juegos.
- **Formatos:** `.cci`, `.3ds`, `.cxi` (desencriptados). Los dumps cifrados y los `.cia` de eShop requieren las claves de tu propia consola: `--boot9 boot9.bin` (y `--keys` / `--seeddb` según el caso).
- **boot9.bin:** se menciona únicamente en `README-3dsrecomp.md` para descifrar dumps cifrados/`.cia`; **no** se distribuye ni se busca aquí. No descargues claves ni BIOS con copyright.
- Las tablas de `nsmb2`, `metroid`, `acnl` y `tomodachi` en `README-3dsrecomp.md` son juegos de Nintendo, **no Skylanders**; solo aplican a este repositorio los formatos/requisitos y la licencia EUPL-1.2 del recompilador 3DS.

## Requisitos del sistema (Linux x86-64)

- Procesador x86-64 con **SSE4.1** (la mayoría desde 2011).
- Controlador de gráficos con **Vulkan**.
- Aproximadamente 8 GB libres por juego (10 GB para SuperChargers).
- Un mando (Xbox o compatible); teclado y ratón funcionan también. Portal of Power real es opcional.

### Portal of Power (regla udev, solo referencia)

El archivo `app/70-portal-of-power.rules` del directorio de juego (no se copia a este repo) establece permisos `MODE="0660"` con `TAG+="uaccess"` para los dispositivos USB/HID del Portal of Power (vendor `1430`, productos `0150` y `1f17`): portales PS3, Wii, Wii U HID y el portal USB de Xbox 360. Esto permite acceder al portal desde usuario sin ser root. Instálalo manualmente si usas un portal real.

## Uso

```bash
# Desde este repositorio
bash -n install.sh          # valida sintaxis (no ejecuta)
./install.sh                # ejecuta el instalador (opcional)
./launch-coreoflight.sh     # lanza Core of Light
./verificar-copias.sh       # comprueba copias de discos/saves
```

## Documentación corregida (puntos verificados)

1. **SuperChargers Title ID:** no figura en `README-SuperChargersRecomp.md`. Se omite intencionadamente; no se usa `415608E9` (eso es Swap Force).
2. **SuperChargers, 4 discos europeos + USA:** En/De, Es/It, Fr/Nl, Escandinavia (Sv,No,Da,Fi) y USA (En/Fr).
3. **Title updates:** Trap Team sí tiene uno documentado (USA), además de SuperChargers (1.06) e Imaginators (1.1.0), ambos solo disco USA.
4. **3DS:** cartuchos europeos por ahora; `boot9.bin` solo para descifrar dumps cifrados/`.cia` en `README-3dsrecomp.md`.
5. **app/70-portal-of-power.rules:** reglas udev de permiso para portales de poder (resumen arriba; no se incluye en el repo).

Si un dato técnico no aparece literalmente en los archivos de `logs/README-*.md`, se escribe `"No especificado en la doc local"` y no se rellena.

## Licencia

MIT (código y documentación de este repositorio). Los juegos y sus datos siguen siendo propiedad de sus dueños; debes poseerlos y suministrarlos tú mismo. Skylanders es una marca de Activision.
