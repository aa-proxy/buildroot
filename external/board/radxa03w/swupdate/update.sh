#!/bin/sh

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

case "$1" in
preinst)
	check_links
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
