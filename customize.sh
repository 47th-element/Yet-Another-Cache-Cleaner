#!/system/bin/sh

. "$MODPATH/cleaner.sh"

select_auto_interval 60
write_auto_interval_days "$SELECTED_INTERVAL_DAYS" || exit 1

if [ "$SELECTED_INTERVAL_DAYS" -gt 0 ]; then
    select_next_boot_clean
    if [ "$SELECTED_NEXT_BOOT_CLEAN" -eq 1 ]; then
        printf '0\n' > "$LAST_RUN_FILE" || exit 1
    else
        mark_run
    fi
else
    mark_run
fi

update_module_description

