#!/bin/sh

# Size of rootfs.ext4 (BR2_TARGET_ROOTFS_EXT2_SIZE) in 512-byte sectors.
# genimage sizes the rootfs partitions to the image, so older images have
# smaller partitions that the new image does not fit in.
ROOTFS_SECTORS=409600

# Images older than the eMMC support boot without /etc/radxa_init, so the
# /dev/aa-* links that sw-description writes to do not exist. Refuse the
# update there instead of writing to a missing device: such systems need a
# full reflash.
check_links() {
	if [ ! -e /dev/aa-rootfsA ] || [ ! -e /dev/aa-rootfsB ]; then
		echo "update.sh: /dev/aa-rootfsA/B missing, a full reflash is required" >&2
		exit 1
	fi
}

# Refuse the update when a rootfs partition is smaller than the image.
check_size() {
	for link in /dev/aa-rootfsA /dev/aa-rootfsB; do
		dev="$(basename "$(readlink -f "$link")")"
		sectors="$(cat "/sys/class/block/$dev/size" 2>/dev/null)"
		if [ -z "$sectors" ] || [ "$sectors" -lt "$ROOTFS_SECTORS" ]; then
			echo "update.sh: $link ($dev) is smaller than the new rootfs image, a full reflash is required" >&2
			exit 1
		fi
	done
}

case "$1" in
preinst)
	check_links
	check_size
	;;
postinst)
	check_links
	ROOTFS="$(swupdate -g)"
	case "$ROOTFS" in
		*p2) fw_setenv bootpart 3 ;;
		*)   fw_setenv bootpart 2 ;;
	esac
	fw_setenv ustate 1
	;;
esac

exit 0
