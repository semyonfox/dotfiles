#!/usr/bin/env bash
# Machine-aware power profile helper.
#
# Profiles are selected by ~/.config/dotfiles/machine-profile, which is owned by
# host packages such as pc/, laptop/, and server/. Laptop writes go through the
# local privileged /usr/local/bin/power-mode-write helper when present.
set -euo pipefail

home_dir="${HOME:-/home/semyon}"
config_home="${XDG_CONFIG_HOME:-$home_dir/.config}"
cache_home="${XDG_CACHE_HOME:-$home_dir/.cache}"
profile_file="$config_home/dotfiles/machine-profile"
cache_file="$cache_home/power-mode"
writer="${POWER_MODE_WRITER:-/usr/local/bin/power-mode-write}"

machine_profile="${DOTFILES_MACHINE_PROFILE:-}"
if [[ -z "$machine_profile" ]]; then
    machine_profile="$(cat "$profile_file" 2>/dev/null || echo unknown)"
fi

mkdir -p "$(dirname "$cache_file")"
exec 9>"${cache_file}.lock"
flock 9

current_mode() {
    cat "$cache_file" 2>/dev/null || echo balanced
}

write_mode() {
    printf '%s\n' "$1" > "$cache_file"
    pkill -RTMIN+8 waybar 2>/dev/null || true
}

has_battery() {
    compgen -G /sys/class/power_supply/BAT\* >/dev/null
}

ac_online() {
    local supply online
    for supply in /sys/class/power_supply/A{C,DP}* /sys/class/power_supply/ACAD*; do
        [[ -e "$supply/online" ]] || continue
        online="$(cat "$supply/online" 2>/dev/null || echo 0)"
        [[ "$online" == 1 ]] && return 0
    done
    ! has_battery
}

write_if_writable() {
    local value=$1 path=$2
    [[ -w "$path" ]] || return 0
    printf '%s\n' "$value" > "$path" 2>/dev/null || true
}

priv_write() {
    [[ -x "$writer" ]] || return 0
    sudo -n "$writer" "$@" >/dev/null 2>&1 || true
}

for_each_cpu() {
    local callback=$1 value=$2 cpu_path cpu_id
    for cpu_path in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
        [[ -d "$cpu_path" ]] || continue
        cpu_id="$(basename "$(dirname "$cpu_path")" | tr -dc 0-9)"
        "$callback" "$cpu_id" "$value"
    done
}

set_governor_all() { for_each_cpu set_governor_one "$1"; }
set_epp_all() { for_each_cpu set_epp_one "$1"; }
set_epb_all() { for_each_cpu set_epb_one "$1"; }

set_governor_one() { priv_write governor "$2" "$1"; }
set_epp_one() { priv_write epp "$2" "$1"; }
set_epb_one() { priv_write epb "$2" "$1"; }
# sustained cpu power limit in watts. the firmware holds it at 15, performance lifts it to PL2 (64)
set_pl1() { priv_write pl1 "$1"; }

apply_desktop_performance() {
    local policy gpu

    for policy in /sys/devices/system/cpu/cpufreq/policy*; do
        [[ -d "$policy" ]] || continue
        grep -qw performance "$policy/scaling_available_governors" 2>/dev/null &&
            write_if_writable performance "$policy/scaling_governor"
        grep -qw performance "$policy/energy_performance_available_preferences" 2>/dev/null &&
            write_if_writable performance "$policy/energy_performance_preference"
    done

    while IFS= read -r gpu; do
        gpu="${gpu%/power_dpm_force_performance_level}"
        write_if_writable high "$gpu/power_dpm_force_performance_level"
        [[ -e "$gpu/pp_power_profile_mode" ]] &&
            write_if_writable 1 "$gpu/pp_power_profile_mode"
    done < <(find /sys/devices -name power_dpm_force_performance_level -type f 2>/dev/null)

    write_mode performance
}

apply_laptop() {
    local powerprofiles=$1 governor=$2 epp=$3 epb=$4 pl1=$5 mode=$6

    set_governor_all "$governor"
    if [[ "$(powerprofilesctl get 2>/dev/null || true)" != "$powerprofiles" ]]; then
        powerprofilesctl set "$powerprofiles" 2>/dev/null || true
    fi
    set_epp_all "$epp"
    set_epb_all "$epb"
    set_pl1 "$pl1"
    write_mode "$mode"
}

# performance keeps the 64 W limit and firmware profile but lets idle cores clock down.
# the performance governor or EPP held every core near 4.3 GHz at idle
apply_laptop_performance() {
    apply_laptop performance powersave balance_performance 0 64 performance
}

# balanced follows the power source, AC tuning when plugged in and battery tuning when not
apply_laptop_balanced() {
    if ac_online; then
        apply_laptop balanced powersave balance_performance 4 28 balanced
    else
        apply_laptop balanced powersave balance_power 8 15 balanced
    fi
}

apply_laptop_power_saver() {
    apply_laptop power-saver powersave power 15 15 power-saver
}

apply_laptop_extras() {
    local epb=$1 pl1=$2 mode=$3

    set_epb_all "$epb"
    set_pl1 "$pl1"
    write_mode "$mode"
}

wait_for_power_profile() {
    local expected=$1 current

    for _ in {1..40}; do
        current="$(powerprofilesctl get 2>/dev/null || true)"
        [[ "$current" == "$expected" ]] && return 0
        sleep 0.05
    done

    printf 'power profile did not settle on %s; current profile is %s\n' \
        "$expected" "${current:-unknown}" >&2
    return 1
}

apply_noctalia_profile() {
    local requested=$1 origin=${2:-external} current

    # Noctalia fires this hook from its optimistic local state update, while
    # power-profiles-daemon is still writing EPP on each CPU. Wait for the
    # daemon to finish so our direct tuning cannot make that write fail EBUSY.
    current="$(powerprofilesctl get 2>/dev/null || true)"
    if [[ "$origin" != noctalia && "$current" != "$requested" ]]; then
        return 0
    fi

    if [[ "$requested" != performance ]]; then
        # intel_pstate rejects non-performance EPP while its pseudo-governor is
        # performance. performance selects that governor, so unlock EPP before asking
        # power-profiles-daemon to move back down.
        set_governor_all powersave
    fi
    if [[ "$current" != "$requested" ]]; then
        powerprofilesctl set "$requested"
    fi
    wait_for_power_profile "$requested"

    case "$requested" in
        performance)
            # power-profiles-daemon just wrote EPP performance, relax it like apply_laptop_performance
            set_governor_all powersave
            set_epp_all balance_performance
            apply_laptop_extras 0 64 performance
            ;;
        balanced)
            if ac_online; then
                apply_laptop_extras 4 28 balanced
            else
                apply_laptop_extras 8 15 balanced
            fi
            ;;
        power-saver) apply_laptop_extras 15 15 power-saver ;;
        *) usage ;;
    esac
}

apply_mode() {
    local requested=$1

    case "$machine_profile" in
        laptop)
            case "$requested" in
                performance) apply_laptop_performance ;;
                balanced) apply_laptop_balanced ;;
                power-saver) apply_laptop_power_saver ;;
                auto)
                    # performance drops to balanced on battery, power-saver is kept either way
                    target="$(current_mode)"
                    ac_online || [[ "$target" != performance ]] || target=balanced
                    apply_mode "$target"
                    ;;
                on-ac)
                    # pick up the AC tuning, an explicit performance or power-saver is left alone
                    [[ "$(current_mode)" == balanced ]] && apply_laptop_balanced || true
                    ;;
                on-battery)
                    # keep an explicit power-saver, everything else goes to battery tuning
                    [[ "$(current_mode)" == power-saver ]] || apply_laptop_balanced
                    ;;
                *)
                    usage
                    ;;
            esac
            ;;
        pc|desktop)
            case "$requested" in
                performance|balanced|power-saver|auto|on-ac|on-battery)
                    apply_desktop_performance
                    ;;
                *)
                    usage
                    ;;
            esac
            ;;
        *)
            case "$requested" in
                status) ;;
                *) write_mode "$requested" ;;
            esac
            ;;
    esac
}

cycle() {
    case "$machine_profile:$(current_mode)" in
        laptop:balanced) apply_laptop_performance ;;
        laptop:performance) apply_laptop_power_saver ;;
        laptop:*) apply_laptop_balanced ;;
        *) apply_desktop_performance ;;
    esac
}

status() {
    local pl1=none gov=none epp=none epb=none ppd=none gpu_dpm=none gpu_profile=none lact=inactive lact_profile=none

    gov="$(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null || echo none)"
    epp="$(cat /sys/devices/system/cpu/cpufreq/policy0/energy_performance_preference 2>/dev/null || echo none)"
    epb="$(cat /sys/devices/system/cpu/cpu0/power/energy_perf_bias 2>/dev/null || echo none)"
    ppd="$(powerprofilesctl get 2>/dev/null || echo none)"
    [[ -r /sys/class/powercap/intel-rapl-mmio:0/constraint_0_power_limit_uw ]] &&
        pl1="$(( $(cat /sys/class/powercap/intel-rapl-mmio:0/constraint_0_power_limit_uw) / 1000000 ))W"
    gpu_dpm="$(find /sys/devices -name power_dpm_force_performance_level -type f -exec cat {} \; 2>/dev/null | head -n1)"
    gpu_profile="$(find /sys/devices -name pp_power_profile_mode -type f -exec awk '/[*]/ {gsub(/[*:]/, "", $2); print $2; exit}' {} \; 2>/dev/null | head -n1)"
    [[ -n "$gpu_dpm" ]] || gpu_dpm=none
    [[ -n "$gpu_profile" ]] || gpu_profile=none

    if command -v lact >/dev/null 2>&1 && systemctl is-active --quiet lactd.service 2>/dev/null; then
        lact=active
        lact_profile="$(lact cli profile get 2>/dev/null | awk -F': ' '/Current profile/ {print $2; found=1} END {if (!found) print "none"}')"
    fi

    printf 'machine_profile: %s\nmode: %s\nac: %s\npowerprofilesctl: %s\ncpu_pl1: %s\ncpu_governor: %s\ncpu_epp: %s\ncpu_epb: %s\ngpu_dpm: %s\ngpu_profile: %s\nlact: %s\nlact_profile: %s\n' \
        "$machine_profile" \
        "$(current_mode)" \
        "$(ac_online && echo on || echo off)" \
        "$ppd" \
        "$pl1" \
        "$gov" \
        "$epp" \
        "$epb" \
        "$gpu_dpm" \
        "$gpu_profile" \
        "$lact" \
        "$lact_profile"
}

usage() {
    echo "usage: $0 {performance|balanced|power-saver|cycle|auto|on-ac|on-battery|status|noctalia PROFILE ORIGIN}" >&2
    exit 1
}

case "${1:-status}" in
    cycle) cycle ;;
    status) status ;;
    noctalia)
        [[ $# -eq 3 ]] || usage
        apply_noctalia_profile "$2" "$3"
        status
        ;;
    performance|balanced|power-saver|auto|on-ac|on-battery)
        apply_mode "$1"
        status
        ;;
    *) usage ;;
esac
