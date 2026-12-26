# gnirix: Gniri en NixOS

Equivalente de Gniri en NixOS (GNOME + Niri desde GDM, mismos servicios), con
kernel CachyOS compilado para x86-64-v3, scx_lavd, Secure Boot con tus propias
claves, los mismos módulos de kernel que Gniri y tus dotfiles de la rama
`home` enlazados como hacía Stow. Solo es un borrador: evalúa sin errores
contra nixos-unstable del 24 de diciembre de 2026, pero no se ha instalado.

```
flake.nix                 entradas y la configuración `gniri`
user.nix                  usuario, host y zona horaria (rellenar)
hosts/desktop/            stateVersion y hardware-configuration.nix (MARCADOR)
modules/boot.nix          Secure Boot con lanzaboote y claves propias
modules/kernel.nix        CachyOS latest v3, LTS v3 de respaldo, scx_lavd
modules/hardware.nix      módulos, firmware y reglas udev de Gniri
modules/v3.nix            overlay v3 selectivo (ejemplo con Octave y FFmpeg)
modules/system.nix        red, audio, tuned, zram, Tailscale, Podman, Flatpak,
                          actualización semanal sin reinicio (como Gniri)
modules/desktop.nix       GDM, GNOME mínimo, Niri, Waybar, Fuzzel, Mako...
modules/home.nix          home-manager con tus dotfiles de la rama home
```

## Dotfiles

`modules/home.nix` no copia tus archivos: los toma del input `dotfiles`
(rama `home` de tu repo) y enlaza archivo por archivo los mismos paquetes que
tu Makefile. Al compilar reescribe solo las rutas de Fedora que no existen en
NixOS: el agente polkit en `autostart.kdl`, `wl-paste` en los servicios del
portapapeles, los plugins de zsh, bash-completion y el shebang de
`dotfiles-gnome`. Tu repo sigue sirviendo igual en Gniri.

- Traer tus últimos cambios: `nix flake update dotfiles`.
- Probar sin hacer push: `--override-input dotfiles path:/home/efrain/dotfiles`.
- Oh My Zsh sigue como hoy: corre una vez `scripts/install-zsh.sh` de tu repo.

## v3: qué se compila y qué se descarga

- **Kernel:** se descarga ya compilado en v3 desde la caché de
  nix-cachyos-kernel (rama `release`, solo avanza cuando el kernel ya está en
  caché). Requiere CPU x86-64-v3:
  `/lib64/ld-linux-x86-64.so.2 --help | grep supported`.
- **Resto del sistema:** viene de cache.nixos.org en x86-64 base.
- **Paquetes v3 extra:** los que añadas en `modules/v3.nix` se compilan en tu
  máquina en cada cambio de versión. Úsalo para paquetes hoja con cómputo
  pesado. No pongas `gcc.arch` en `nixpkgs.hostPlatform`: recompilarías todo.

## Módulos de kernel

Gniri no instala módulos fuera del árbol del kernel: usa los paquetes completos
`kernel-modules` y `kernel-modules-extra`, carga `uinput` al arrancar y añade
reglas udev. `modules/hardware.nix` hace lo mismo sobre el kernel CachyOS:

- **Al arrancar:** `uinput` (Steam Input y mandos virtuales).
- **En el initrd:** NVMe, SATA, USB, SD y virtio, para arrancar en cualquier
  equipo o VM.
- **Firmware:** todo el redistribuible, la base regulatoria Wi-Fi y el
  microcódigo AMD e Intel.
- **Reglas udev:** Steam, Logitech (solaar), OpenRGB con I²C, libratbag y
  llaves U2F.
- **Chequeo:** igual que `validate-image.sh` de Gniri, la generación no se
  construye si al kernel le falta `uinput`, `wacom`, `amdgpu`, `zram`,
  `virtio_gpu` o `virtio_console`. Si un kernel nuevo pierde uno, te quedas
  en la generación anterior.

Si más adelante necesitas un módulo externo (por ejemplo `v4l2loopback` o
NVIDIA propietario), va en `boot.extraModulePackages` con
`config.boot.kernelPackages.<módulo>`, que se compila contra el kernel CachyOS.

## Secure Boot

Gniri arranca con la cadena firmada de Fedora y Microsoft. NixOS no tiene
kernel firmado por terceros, así que `modules/boot.nix` usa lanzaboote, que
firma cada generación con claves tuyas. Las claves de Microsoft se inscriben
también para no romper las Option ROMs de GPU y red.

1. Instala con Secure Boot apagado en el firmware (la primera vez arranca sin
   firmar).
2. En el primer arranque se crean tus claves en `/var/lib/sbctl` y se vuelve a
   firmar `/boot`. Comprueba con `sudo sbctl verify`: los `kernel-*.efi` sin
   firmar son normales.
3. Entra al firmware, activa Secure Boot y elige **Reset to Setup Mode** o
   borra la Platform Key. No uses "Clear All Secure Boot Keys", que borra la
   lista de revocación (dbx).
4. Reinicia: systemd-boot inscribe las claves y desde ese arranque Secure Boot
   queda activo. `sbctl status` debe decir `Secure Boot: ✓ Enabled`.

Guarda una copia de `/var/lib/sbctl` fuera del equipo: sin esas claves, para
reinstalar hay que volver a poner el firmware en Setup Mode. No lo probé en
hardware real.

## Instalación (primero en una VM)

1. Arranca la ISO mínima de NixOS. Crea una partición EFI de 1 GB con etiqueta
   `BOOT` y una btrfs con etiqueta `nixos`, y móntalas en `/mnt` y `/mnt/boot`.
2. `nixos-generate-config --root /mnt` y copia el
   `hardware-configuration.nix` generado sobre `hosts/desktop/`.
3. Edita `user.nix`.
4. Instala con la caché del kernel activa desde el principio:

   ```sh
   sudo nixos-install --flake .#gniri \
     --option extra-substituters https://cache.lantian.pub/lantian \
     --option extra-trusted-public-keys lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=
   ```

5. Al arrancar, `passwd efrain` desde root si no pusiste contraseña, y copia
   este repo a `~/nixos` con `git clone https://github.com/efpalaciosmo/gnirix ~/nixos`
   (lo usa la actualización automática).
6. Cambios: `sudo nixos-rebuild switch --flake ~/nixos#gniri`. Volver atrás:
   elegir otra generación en el menú, o `nixos-rebuild switch --rollback`.

## Qué cambia frente a Gniri

- **Secure Boot:** con tus claves (lanzaboote) en vez de las de Fedora.
- **SELinux:** NixOS no lo tiene.
- **Firewall:** el de NixOS (nftables) en vez de firewalld.
- **Flathub:** sin el servicio de Gniri; `flatpak remote-add --user flathub
  https://dl.flathub.org/repo/flathub.flatpakrepo` una vez.
- **Sin registro, CI ni ISO:** el `flake.lock` fija todo y cada generación
  queda en el menú de arranque.

No pude comprobar desde aquí que la caché de nix-cachyos-kernel tenga este
kernel (el host no estaba permitido en mi red); su documentación dice que la
rama `release` solo apunta a kernels ya compilados.

## Subir este repo a GitHub

Desde esta carpeta, con `gh` iniciado en tu cuenta:

```sh
git init -b main
git add -A
git commit -m "gnirix: Gniri en NixOS"
gh repo create gnirix --private --source . --push
```

El primer `nix flake lock` (o el primer `nixos-rebuild`) crea `flake.lock`;
haz commit de él para fijar las versiones.
