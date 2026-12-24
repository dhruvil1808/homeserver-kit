# title: Encrypted swap
# who: agent
# Swap can hold passwords that were in memory. This gives the swap partition a new random key
# at every start. Skipped when there is no swap partition. Hibernation stops working.
part(){ awk '$1!~/^#/&&$3=="swap"{print $1;exit}' /etc/fstab; }
dev(){ findfs "$(part)" 2>/dev/null || part; }
wanted(){ [ -n "$(part)" ] && { [[ $(part) = /dev/mapper/cryptswap ]] || [ "$(lsblk -n -d -o TYPE "$(dev)" 2>/dev/null)" = part ]; }; }
finished(){ [ "$(part)" = /dev/mapper/cryptswap ] && swapon --show=NAME --noheadings | grep -q dm-; }
perform(){
  [ "$(part)" = /dev/mapper/cryptswap ] || {
    local d id; d=$(dev); id=$(blkid -s PARTUUID -o value "$d"); [ -n "$id" ] || stop "The swap partition has no permanent name"
    [ "$(blkid -s TYPE -o value "$d")" = swap ] || stop "$d is not swap, nothing changed"
    apt_get cryptsetup; cp -a /etc/fstab /etc/fstab.before-kit; cp -a /etc/crypttab /etc/crypttab.before-kit 2>/dev/null
    swapoff "$d" 2>/dev/null; wipefs -aq "$d"
    echo "cryptswap PARTUUID=$id /dev/urandom swap,cipher=aes-xts-plain64,size=512,discard,nofail" >> /etc/crypttab
    awk '$1!~/^#/&&$3=="swap"&&!n{print "/dev/mapper/cryptswap none swap sw,nofail 0 0";n=1;next}{print}' /etc/fstab.before-kit > /etc/fstab
    [ -d /etc/initramfs-tools/conf.d ] && { echo RESUME=none > /etc/initramfs-tools/conf.d/resume; update-initramfs -u >/dev/null 2>&1; }; }
  systemctl daemon-reload; systemctl start systemd-cryptsetup@cryptswap.service && swapon -a || stop "Swap did not start. The old files are /etc/fstab.before-kit and /etc/crypttab.before-kit"
}
