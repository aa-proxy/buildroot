#!/bin/sh

case "$1" in
postinst)
	ROOTFS="$(swupdate -g)"
	case "$ROOTFS" in
		*p2) fw_setenv bootpart 3 ;;
		*)   fw_setenv bootpart 2 ;;
	esac
	fw_setenv ustate 1
	;;
esac

exit 0
