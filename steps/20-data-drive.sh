# title: Second drive for movies, photos and backups
# who: person
# Mounts a second drive at /srv/data. You choose: keep a drive that already has files on it,
# or erase one and encrypt it. Erasing needs you to type the drive's name. The computer's
# security chip then unlocks it at every start, and you get a recovery key to write down.
# An agent must never run this step.
wanted(){ on DATA_DRIVE; }
finished(){ mountpoint -q /srv/data && [ -d /srv/data/photos ]; }
perform(){
  [ -t 0 ] || person "Run this in a terminal yourself: sudo ./install.sh run data-drive"
  local sys d part uuid how
  if ! mountpoint -q /srv/data; then
    sys=$(lsblk -s -l -n -o NAME,TYPE "$(findmnt -n -o SOURCE / | cut -d'[' -f1)" | awk '$2=="disk"{print $1}')
    echo; lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS; echo; say "The system is on: $sys"
    read -rp "  Type 'keep' to use a partition that already has files, or 'erase' to wipe a whole drive: " how
    install -d /srv/data
    case $how in
    keep) read -rp "  Partition name, such as sdb1: " part; [ -b "/dev/$part" ] || stop "No such partition"
      uuid=$(blkid -s UUID -o value "/dev/$part"); case $(blkid -s TYPE -o value "/dev/$part") in ext4|xfs|btrfs) ;; *) stop "Only ext4, xfs or btrfs partitions can be kept";; esac
      echo "UUID=$uuid /srv/data auto noatime,nofail,x-systemd.device-timeout=60s 0 2" >> /etc/fstab;;
    erase) read -rp "  Drive to erase, such as sdb: " d; [ "$(lsblk -d -n -o TYPE "/dev/$d" 2>/dev/null)" = disk ] || stop "No such drive"
      grep -qx "$d" <<<"$sys" && stop "That drive holds the system"
      [ -z "$(lsblk -n -o MOUNTPOINTS "/dev/$d" | tr -d '[:space:]')" ] || stop "Something on $d is in use. Unmount it first"
      echo; lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL "/dev/$d"; echo; say "EVERYTHING on this drive will be lost."
      read -rp "  Type the drive's name again to erase it: " part; [ "$part" = "$d" ] || stop "Not the same, nothing erased"
      apt_get cryptsetup fdisk
      wipefs -aq "/dev/$d" && echo 'type=linux' | sfdisk -q --label gpt "/dev/$d" && udevadm settle || stop "Could not partition $d"
      part=$(lsblk -l -n -o NAME,TYPE "/dev/$d" | awk '$2=="part"{print $1;exit}')
      ( umask 077; head -c 64 /dev/urandom > /run/kit-key ); trap 'rm -f /run/kit-key' EXIT
      cryptsetup luksFormat -q --type luks2 --cipher aes-xts-plain64 --key-size 512 --key-file /run/kit-key "/dev/$part" || stop "Encrypting failed"
      echo; say "RECOVERY KEY. Write it down and keep it away from this computer. It is shown once:"; echo
      systemd-cryptenroll --unlock-key-file=/run/kit-key --recovery-key "/dev/$part" || stop "No recovery key made"
      read -rp "  Press Enter when it is written down "
      uuid=$(blkid -s UUID -o value "/dev/$part")
      if systemd-creds has-tpm2 --quiet; then
        systemd-cryptenroll --unlock-key-file=/run/kit-key --tpm2-device=auto --tpm2-pcrs=7 "/dev/$part" || stop "The security chip did not accept it"
        cryptsetup luksRemoveKey -q "/dev/$part" /run/kit-key
        put usr/local/sbin/wait-for-quiet-tpm 755; put "etc/systemd/system/systemd-cryptsetup@homedata.service.d/steady.conf"
        echo "homedata UUID=$uuid none tpm2-device=auto,headless=true,nofail" >> /etc/crypttab
      else
        say "This computer has no security chip, so the key is kept on the system drive. That protects the data drive only when it is taken on its own."
        install -m 400 /run/kit-key /etc/homedata.key; echo "homedata UUID=$uuid /etc/homedata.key luks,nofail" >> /etc/crypttab
      fi
      put etc/systemd/system/media-drive-retry.service
      systemctl daemon-reload; systemctl start systemd-cryptsetup@homedata.service || stop "The drive does not unlock by itself. Nothing on it yet, so it is safe to start over"
      mkfs.ext4 -q -L homedata /dev/mapper/homedata
      echo "/dev/mapper/homedata /srv/data ext4 noatime,nofail,x-systemd.device-timeout=60s 0 2" >> /etc/fstab;;
    *) stop "Nothing changed";;
    esac
    systemctl daemon-reload; mount /srv/data || stop "Could not mount it. Check the last line of /etc/fstab"
  fi
  local f; for f in movies shows photos music; do install -d -o "$(get OWNER_UID)" -g "$(get OWNER_GID)" "/srv/data/$f"; done
}
