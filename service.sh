#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/cleaner.sh"

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 5
done
sleep 60

AUTO_CLEAN_DAYS=$(get_auto_clean_days)
if [ "$AUTO_CLEAN_DAYS" -gt 0 ] &&
    is_due "$((AUTO_CLEAN_DAYS * 86400))"; then
    if run_maintenance; then
        mark_run
    fi

    update_module_description
fi

exit 0
