#!/system/bin/sh

LOG_DIR=/data/adb/YACC
AUTO_CLEAN=$LOG_DIR/auto_clean
LAST_RUN_FILE=$LOG_DIR/last.clean
mkdir -p "$LOG_DIR"

last_run() {
    last=0
    [ -f "$LAST_RUN_FILE" ] && last=$(cat "$LAST_RUN_FILE")
    case "$last" in ''|*[!0-9]*) last=0 ;; esac
    echo "$last"
}

mark_run() { date +%s > "$LAST_RUN_FILE"; }

is_due() {
    [ $(( $(date +%s) - $(last_run) )) -gt "$1" ]
}

get_auto_clean_days() {
    interval_days=60
    if [ -f "$AUTO_CLEAN" ]; then
        interval_days=$(cat "$AUTO_CLEAN")
    fi

    case "$interval_days" in
        0|15|30|60|90) ;;
        *)
            interval_days=60
            ;;
    esac

    echo "$interval_days"
}

write_auto_interval_days() {
    case "$1" in
        0|15|30|60|90) ;;
        *) return 1 ;;
    esac

    printf '%s\n' "$1" > "$AUTO_CLEAN"
}

update_module_description() {
    module_dir=${MODDIR:-$MODPATH}
    [ -n "$module_dir" ] || return 1

    module_prop=$module_dir/module.prop
    [ -f "$module_prop" ] || return 1

    interval_days=$(get_auto_clean_days)
    if [ "$interval_days" -eq 0 ]; then
        next_clean=Never
    else
        next_epoch=$(( $(last_run) + interval_days * 86400 ))
        now=$(date +%s)
        if [ "$now" -gt "$next_epoch" ]; then
            next_clean="due on next reboot"
        else
            next_clean=$(date -d "@$next_epoch" '+%Y-%m-%d') || return 1
        fi
    fi

    sed -i "s|^description=.*|description=Simple and minimal cache cleaner. Next clean: $next_clean|" "$module_prop"
}

wait_volume_key() {
    while true; do
        event=$(getevent -lqc 1 2>/dev/null)
        case "$event" in
            *KEY_VOLUMEUP*DOWN*)   return 0 ;;
            *KEY_VOLUMEDOWN*DOWN*) return 1 ;;
        esac
    done
}

menu_print() {
    if command -v ui_print >/dev/null 2>&1; then
        ui_print "$*"
    else
        echo "$*"
    fi
}

interval_for_index() {
    case "$1" in
        0) echo 15 ;;
        1) echo 30 ;;
        2) echo 60 ;;
        3) echo 90 ;;
        4) echo 0 ;;
    esac
}

show_interval_choice() {
    case "$1" in
        15) echo "15 days" ;;
        30) echo "30 days" ;;
        60) echo "60 days" ;;
        90) echo "90 days" ;;
        *) echo "Never run automatically" ;;
    esac
}

select_auto_interval() {
    interval_index=2
    initial_interval=${1:-$(get_auto_clean_days)}
    case "$initial_interval" in
        15) interval_index=0 ;;
        30) interval_index=1 ;;
        60) interval_index=2 ;;
        90) interval_index=3 ;;
        0) interval_index=4 ;;
    esac
    menu_print ""
    menu_print "Select automatic clean and fstrim interval."
    menu_print "Options:
    - 15 days
    - 30 days
    - 60 days (recommended)
    - 90 days
    - Never run automatically"
    menu_print ""
    menu_print "Vol UP = next option; Vol DOWN = confirm."
    interval_days=$(interval_for_index "$interval_index")
    menu_print ""
    menu_print "Selected: $(show_interval_choice "$interval_days")"

    while true; do
        interval_days=$(interval_for_index "$interval_index")
        if wait_volume_key; then
            interval_index=$(( (interval_index + 1) % 5 ))
            interval_days=$(interval_for_index "$interval_index")
            menu_print "Selected: $(show_interval_choice "$interval_days")"
        else
            SELECTED_INTERVAL_DAYS=$interval_days
            return 0
        fi
    done
}

select_next_boot_clean() {
    selected=1
    menu_print ""
    menu_print "Run a clean on the next reboot?"
    menu_print ""
    menu_print "Selected: Yes"

    while true; do
        if wait_volume_key; then
            selected=$(( 1 - selected ))
            if [ "$selected" -eq 1 ]; then
                menu_print "Selected: Yes"
            else
                menu_print "Selected: No"
            fi
        else
            SELECTED_NEXT_BOOT_CLEAN=$selected
            return 0
        fi
    done
}

clean_cache() {
    if cmd package trim-caches 999G >/dev/null 2>&1; then
        return 0
    else
        status=$?
    fi

    return "$status"
}

run_fstrim() {
    status=0
    for p in /cache /data; do
        if ! fstrim -v "$p" >/dev/null 2>&1; then
            status=1
        fi
    done
    return "$status"
}

run_maintenance() {
    clean_cache
    clean_status=$?
    run_fstrim
    fstrim_status=$?

    [ "$clean_status" -eq 0 ] && [ "$fstrim_status" -eq 0 ]
}
