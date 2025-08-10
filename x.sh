#!/bin/bash
set -e

ROOT_PART="/dev/sda4"
EFI_PART="/dev/sda1"
HOSTNAME="arch-pc"
USERNAME="user"
PASSWORD="1234"

echo "[1/7] تهيئة قسم الجذر إلى ext4..."
mkfs.ext4 -F "$ROOT_PART"

echo "[2/7] تركيب القسم الجذر..."
mount "$ROOT_PART" /mnt

echo "[3/7] تركيب قسم EFI..."
mkdir -p /mnt/boot/efi
mount "$EFI_PART" /mnt/boot/efi

echo "[4/7] تثبيت الحزم الأساسية..."
pacstrap /mnt base linux linux-firmware sudo nano networkmanager grub efibootmgr os-prober xorg sddm plasma kde-applications

echo "[5/7] إنشاء ملف fstab..."
genfstab -U /mnt >> /mnt/etc/fstab

echo "[6/7] ضبط النظام داخل chroot..."
arch-chroot /mnt /bin/bash <<EOF
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
hwclock --systohc
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "$HOSTNAME" > /etc/hostname

echo "root:$PASSWORD" | chpasswd

useradd -m -G wheel "$USERNAME"
echo "$USERNAME:$PASSWORD" | chpasswd
echo "%wheel ALL=(ALL) ALL" > /etc/sudoers.d/wheel

systemctl enable NetworkManager
systemctl enable sddm

echo "[7/7] تثبيت وإعداد GRUB على UEFI..."
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=ARCH
grub-mkconfig -o /boot/grub/grub.cfg
EOF

echo "✅ تم تثبيت Arch Linux بنجاح على $ROOT_PART مع KDE Plasma."
echo "يمكنك الآن إعادة التشغيل."

