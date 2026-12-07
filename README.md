# hc-g60-g80_6.18_main

Готовый source (OpenWrt, kernel 6.18) для сборки image под Huastlink HC-G60 и HC-G80 (MT7981B).

## Варианты (Target Profile)

| Profile | Flash | Bootloader | Образы |
|---|---|---|---|
| `huastlink_hc-g60` | 256 MiB SPI-NAND | оригинальный (stock) | factory.bin, sysupgrade.bin |
| `huastlink_hc-g60-ubootmod` | 256 MiB SPI-NAND | OpenWrt U-Boot (UBI) | preloader.bin, bl31-uboot.fip, initramfs-recovery.itb, squashfs-sysupgrade.itb |
| `huastlink_hc-g80` | 128 MiB SPI-NAND | оригинальный (stock) | factory.bin, sysupgrade.bin |
| `huastlink_hc-g80-ubootmod` | 128 MiB SPI-NAND | OpenWrt U-Boot (UBI) | preloader.bin, bl31-uboot.fip, initramfs-recovery.itb, squashfs-sysupgrade.itb |

- **stock** — для обновления оригинального image на OpenWrt 6.18 через web-интерфейс, оригинальный bootloader остаётся.
- **ubootmod** — свой BL2 + BL31/U-Boot 2026.07 (u-boot.fip), разметка UBI (ubootenv, fip, recovery).
  !!! образы ubootmod не работают с оригинальным bootloader, таблица партиций изменена !!!
  `huastlink_hc-g80-ubootmod` заменяет прежний вариант `mt7981_maxis-hcg80` (sysupgrade с него поддерживается).

## Сборка

```
./scripts/feeds update -a && ./scripts/feeds install -a
make menuconfig   # Target Profile: Huastlink HC-G60 / HC-G80 ...
make -j$(nproc)
```

## Установка ubootmod (из OpenWrt со stock-разметкой)

bl2 и FIP там read-only, нужен kmod-mtd-rw:

```
insmod mtd-rw i_want_a_brick=1
mtd write openwrt-mediatek-filogic-huastlink_hc-gX0-ubootmod-preloader.bin bl2
mtd write openwrt-mediatek-filogic-huastlink_hc-gX0-ubootmod-bl31-uboot.fip FIP
```

Дальше: TFTP-сервер 192.168.1.2 с `...-ubootmod-initramfs-recovery.itb`, перезагрузка с зажатым reset,
U-Boot загрузит recovery по TFTP, затем sysupgrade `...-ubootmod-squashfs-sysupgrade.itb`.
Обязательно с подключённым UART (115200 8N1) и backup всех mtd (особенно factory).

В папке /package/outside есть некоторые интересные приложения.
