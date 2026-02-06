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



1. Power On → BIOS/UEFI

What happens here:

- When you switch on the machine, hardware receives power.

- BIOS/UEFI performs POST (Power-On Self Test).

- Detects CPU, RAM, storage, keyboard, GPU.

- Determines which device to boot from (boot order).



Problems people face at this stage:

Problem: No bootable device found
Reason: Boot order wrong
Fix: Fix boot order in BIOS/UEFI

Problem: POST failure beeps
Reason: RAM / hardware failure
Fix: Replace faulty hardware

Problem: Secure Boot blocks Linux
Reason: UEFI secure boot restrictions 
Fix: Disable secure Boot or enroll keys


Interview Question

✔ What is the difference between BIOS and UEFI?
✔ What is POST?

2. Boot Device → MBR/GPT
What happens:

- BIOS/UEFI reads the first sector of the boot disk.

- MBR (first 512 bytes) or EFI System Partition (ESP) in UEFI.

- Loads the bootloader (GRUB stage 1).

Key concepts:

- MBR: max 2TB disk support, 4 primary partitions.

- GPT: supports large disks, 128 partitions, used with UEFI.

✔ Scenario 1: Permission denied while running script
Solution: chmod +x script.sh

✔ Scenario 2: Nginx can't read index.html
Solution: 
sudo chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html
✔ Scenario 3: Docker requires sudo
sudo usermod -aG docker atta
✔ Scenario 4: CI/CD pipeline fails to write files
chmod -R 777 build/


1️⃣ Create a user:
sudo adduser testuser
sudo usermod -aG docker testuser
2️⃣ Create files and change ownership:
touch file1
sudo chown testuser file1
3️⃣ Set permissions:
chmod 755 script.sh
chmod 644 notes.txt

4️⃣ Use sticky bit
chmod +t myfolder

5️⃣ SetGID:chmod g+s shared


 
