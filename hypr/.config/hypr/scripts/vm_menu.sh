#!/bin/bash
# Rofi menu to start and stop quickemu VMs in ~/.quickemu

QUICKEMU_DIR="$HOME/.quickemu"

get_vm_name() {
    basename "$1" .conf
}

is_running() {
    local vm="$1"
    local pid_file="$QUICKEMU_DIR/$vm/$vm.pid"
    [[ -f "$pid_file" ]] || return 1
    local pid
    pid=$(cat "$pid_file" 2>/dev/null)
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null
}

declare -a items
declare -a actions

for conf in "$QUICKEMU_DIR"/*.conf; do
    [[ -f "$conf" ]] || continue
    vm=$(get_vm_name "$conf")
    if is_running "$vm"; then
        items+=("■ Stop $vm")
        actions+=("stop:$vm")
    else
        items+=("▶ Start $vm")
        actions+=("start:$vm")
    fi
done

[[ ${#items[@]} -eq 0 ]] && { notify-send "Quickemu" "No VMs found"; exit; }

choice=$(printf '%s\n' "${items[@]}" | rofi -dmenu -i -p "QuickEmu")
[[ -z "$choice" ]] && exit

for i in "${!items[@]}"; do
    if [[ "${items[$i]}" == "$choice" ]]; then
        action="${actions[$i]}"
        type="${action%%:*}"
        vm="${action##*:}"
        conf="$QUICKEMU_DIR/$vm.conf"
        case "$type" in
            start)
                notify-send "Quickemu" "Starting $vm..."
                nohup quickemu --vm "$conf" &>/dev/null &
                ;;
            stop)
                pid_file="$QUICKEMU_DIR/$vm/$vm.pid"
                if [[ -f "$pid_file" ]]; then
                    pid=$(cat "$pid_file" 2>/dev/null)
                    if kill "$pid" 2>/dev/null; then
                        notify-send "Quickemu" "Stopping $vm..."
                    else
                        notify-send -u critical "Quickemu" "Failed to stop $vm"
                    fi
                fi
                ;;
        esac
        break
    fi
done
