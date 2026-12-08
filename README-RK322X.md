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

## Pruebas pendientes en la caja

- Arranque desde microSD e interfaz
- Audio HDMI, analógico y S/PDIF
- Ethernet, WiFi y Bluetooth
- Mando IR y mandos USB

## Depuración

Consola serie en UART2. U-Boot usa 1500000 baudios; el kernel, 115200.
