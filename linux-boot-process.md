Power On
   ↓
BIOS/UEFI
   ↓
Select Boot Disk
   ↓
MBR/GPT loads GRUB Stage-1
   ↓
GRUB loads kernel + initramfs
   ↓
Kernel initializes hardware
   ↓
Kernel mounts initramfs
   ↓
Kernel mounts root filesystem
   ↓
Executes /sbin/init
   ↓
systemd starts services
   ↓
Login prompt

