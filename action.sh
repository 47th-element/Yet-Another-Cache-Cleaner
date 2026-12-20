#!/system/bin/sh

MODDIR=${0%/*}
. "$MODDIR/cleaner.sh"

action_index=0
echo "Choose an action:"
printf ' - Clean now.\n - Change auto clean schedule.\n - Cancel.'
printf '\n'
printf "Vol UP = next option; Vol DOWN = confirm.\n"
printf '\n'
printf '\nSelected: Clean now\n'

while true; do
    if wait_volume_key; then
        action_index=$(( (action_index + 1) % 3 ))
        case "$action_index" in
            0) action="Clean now" ;;
            1) action="Change auto clean schedule" ;;
            *) action="Cancel" ;;
        esac
        printf 'Selected: %s\n' "$action"
    else
        printf '\n'
        break
    fi
done

case "$action_index" in
    0)
        echo "Running clean and fstrim..."
        if run_maintenance; then
            mark_run
            update_module_description
            echo "Done."
        else
            echo "Cleaning failed."
            exit 1
        fi
        ;;
    1)
        select_auto_interval
        write_auto_interval_days "$SELECTED_INTERVAL_DAYS"
        mark_run
        update_module_description
        printf "\n"
        echo "Automatic clean and fstrim set to $(show_interval_choice "$SELECTED_INTERVAL_DAYS")."
        ;;
    2)
        update_module_description
        echo "Cancelled."
        ;;
    *)
        echo "Invalid action selection."
        exit 1
        ;;
esac
