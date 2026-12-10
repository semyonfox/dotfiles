# Server-only interactive shell overrides.

# the nvidia driver stays on apt hold so unattended-upgrades can't swap its
# userspace libraries under the loaded kernel module. gpu containers then fail
# with an NVML version mismatch until the next reboot. update --reboot is the
# only path that upgrades the driver, as its last step before rebooting
_gpu_driver_pkgs() {
    dpkg-query -W -f '${db:Status-Abbrev} ${Package}\n' 2>/dev/null |
        awk '$1 ~ /^[ih]i/ && $2 ~ /nvidia/ && $2 ~ /-[0-9]+-server($|-)/ {print $2}'
}

_gpu_driver_hold() {
    local -a pkgs=()
    local pkg
    while IFS= read -r pkg; do pkgs+=("$pkg"); done < <(_gpu_driver_pkgs)
    (( ${#pkgs[@]} )) || return 0
    sudo apt-mark hold "${pkgs[@]}" >/dev/null
}

_gpu_driver_pending() {
    apt list --upgradable 2>/dev/null | cut -d/ -f1 | grep -Fxc -f <(_gpu_driver_pkgs)
}

update() {
    local failed=0 step=0 total=4 disk before_used after_used reboot arg
    local reboot_after=0 gpu_pending=0 gpu_upgraded=0
    local -a failed_steps=() skipped=() notes=()
    for arg in "$@"; do
        case "$arg" in
            --reboot) reboot_after=1 ;;
            *) printf 'usage: update [--reboot]\n' >&2; return 2 ;;
        esac
    done
    (( reboot_after )) && total=5
    _update_failed() { printf '!! %s failed\n' "$1"; failed=1; failed_steps+=("$1"); }
    _update_skip() { printf '      %s not installed, skipping\n' "$1"; skipped+=("$1"); }

    _maint_box '1;97' 'Server update'
    disk=$(_maint_disk)
    before_used=${disk%% *}

    _maint_step $((++step)) "$total" 'system packages (apt, gpu driver held)'
    { _gpu_driver_hold && sudo apt update && sudo apt full-upgrade -y &&
        sudo apt autoremove -y && sudo apt autoclean; } || _update_failed apt

    _maint_step $((++step)) "$total" 'snap'
    if command -v snap >/dev/null 2>&1; then
        sudo snap refresh || _update_failed snap
    else
        _update_skip snap
    fi

    _maint_step $((++step)) "$total" 'pipx'
    if command -v pipx >/dev/null 2>&1; then
        "$HOME/.local/bin/update-pipx-venvs" || _update_failed pipx
    else
        _update_skip pipx
    fi

    _maint_step $((++step)) "$total" 'uv tools'
    if command -v uv >/dev/null 2>&1; then
        uv self update 2>/dev/null || true
        uv tool upgrade --all || _update_failed uv
    else
        _update_skip uv
    fi

    gpu_pending=$(_gpu_driver_pending)
    if (( reboot_after )); then
        _maint_step $((++step)) "$total" 'gpu driver (reboot follows)'
        if (( failed )); then
            printf '      skipped, fix the failures above first\n'
        elif (( gpu_pending )); then
            local -a pkgs=()
            local pkg
            while IFS= read -r pkg; do pkgs+=("$pkg"); done < <(_gpu_driver_pkgs)
            { sudo apt-mark unhold "${pkgs[@]}" >/dev/null &&
                sudo apt-get install --only-upgrade -y "${pkgs[@]}"; } || _update_failed 'gpu driver'
            # hold again, picking up any package the new release renamed
            _gpu_driver_hold
            gpu_pending=$(_gpu_driver_pending)
            (( failed )) || { gpu_upgraded=1; notes+=("GPU:      driver upgraded"); }
        else
            printf '      already current\n'
        fi
    elif (( gpu_pending )); then
        notes+=("GPU:      driver update held, run update --reboot")
    fi

    unset -f _update_failed _update_skip
    disk=$(_maint_disk)
    after_used=${disk%% *}
    reboot=$(_maint_reboot_reason)
    # the new driver only loads on boot, whether or not apt flagged it
    (( gpu_upgraded )) && reboot=${reboot:-yes, gpu driver upgraded}
    local -a lines=()
    (( ${#failed_steps[@]} )) && lines+=("Failed:   ${failed_steps[*]}")
    (( ${#skipped[@]} )) && lines+=("Skipped:  ${skipped[*]}")
    (( ${#notes[@]} )) && lines+=("${notes[@]}")
    lines+=("Disk:     $(_maint_human $(( ${after_used:-0} - ${before_used:-0} ))) change on /")
    lines+=("Reboot:   ${reboot:-not needed}")
    if [[ $failed -ne 0 ]]; then
        _maint_box '1;91' 'Update finished with failures' "${lines[@]}"
    else
        _maint_box '1;92' 'Everything is up to date' "${lines[@]}"
    fi
    if [[ -n $reboot && -f /var/run/reboot-required.pkgs ]]; then
        printf '\nPackages asking for a reboot:\n'
        sed 's/^/  /' /var/run/reboot-required.pkgs
    fi

    if (( reboot_after )); then
        if (( failed )); then
            printf 'not rebooting until the failures above are fixed\n'
        elif [[ -n $reboot ]]; then
            printf 'rebooting in 10s, ctrl-c to cancel\n'
            sleep 10 && sudo systemctl reboot
        else
            printf 'no reboot needed\n'
        fi
    fi
    return "$failed"
}
