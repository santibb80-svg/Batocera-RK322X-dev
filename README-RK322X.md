# Batocera para TV box RK322x (experimental)

Estado: sin probar en hardware. La compilación completa de Batocera aún no se ha hecho.

## Compilar

    git submodule update --init
    make rk322x-build

La imagen queda en `output/rk322x/images/batocera/images/`. Usa una microSD de 8 GB o más.

## Cambiar de modelo de caja

Por defecto arranca `rk322x-box-mxq4kpro_r329q`. Desde SSH:

    rk322x-dtb list
    rk322x-dtb switch rk322x-box-mxq4k
    reboot

Si no arranca, edita en el PC la línea `FDT` de `extlinux/extlinux.conf` (partición BATOCERA).

## Origen

- Parches de kernel, DTB, U-Boot y firmware: https://github.com/santibb80-svg/Lakka-RK322x
- Perfil de emuladores: el de RK3128 (Cortex-A7 + Mali-400).
- Lista de emuladores anterior: `board/batocera/rockchip/rk322x/emuladores-originales.txt`

## WiFi (SSV6051 / SSV6X5X)

La caja MXQ4K Pro usa un chip SSV por SDIO (id 0x3030:0x3030). Hay dos drivers que comparten ese id y no pueden cargarse a la vez:

- `ssv6051` (en el kernel, parches propios)
- `ssv6x5x` (paquete `package/batocera/network/ssv6x5x`, basado en cdhigh/armbian_sv6256p)

`/etc/init.d/S07rk322xwifi` lanza `/usr/bin/rk322x-wifi-detect`, que prueba los drivers y se queda con el que crea una interfaz de red. El que funcionó se guarda en `/userdata/system/.rk322x-wifi-driver`.

- Forzar uno: `rk322x.wifi.driver=auto|ssv6x5x|ssv6051` en `batocera.conf`
- Estado: `rk322x-wifi-detect status`
- Registro: `/var/log/rk322x-wifi.log`
- MAC aleatoria persistente (si el eFuse no tiene una válida): `/userdata/system/ssv-wifi-mac`
- Firmware: `ssv6051-sw.bin`, `ssv6x5x-sw.bin` y sus `.cfg` en `/lib/firmware` (de Armbian)

Sin probar en hardware real.

## Pruebas pendientes en la caja

- Arranque desde microSD e interfaz
- Audio HDMI, analógico y S/PDIF
- Ethernet, WiFi y Bluetooth
- Mando IR y mandos USB
- Audio USB (`snd-usb-audio`, añadido como módulo)

## Depuración

Consola serie en UART2. U-Boot usa 1500000 baudios; el kernel, 115200.
