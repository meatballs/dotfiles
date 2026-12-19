# Progress lines for `update`: one when a step starts, one when it ends.
function __update_start --argument-names name
    set -g __update_t0 (date +%s)
    set_color -o; echo "▸ $name"; set_color normal
end

function __update_end --argument-names result msg
    set -l secs (math (date +%s) - $__update_t0)
    if test "$result" = ok
        set_color green; echo -n "  ✓ "
    else
        set_color red; echo -n "  ✗ "
    end
    set_color normal
    echo "$msg ($secs""s)"
end

# Percent used of the disk holding home. GNU df on Linux; macOS's BSD df has no
# --output, and its user data lives on the APFS Data volume rather than /home.
function __update_disk_pct
    if test (uname) = Darwin
        df -P $HOME 2>/dev/null | string match -rg '(\d+)%'
    else
        df --output=pcent /home 2>/dev/null | string match -rg '(\d+)%'
    end
end

function update --description 'Update system packages and tools, then summarise the results'
    set -l tmp (mktemp -d)
    set -l fail
    set -l updated

    echo "Updating… (command output hidden, summary at the end)"
    echo

    # Stop apt's needrestart hook from interrupting with an interactive prompt.
    set -lx NEEDRESTART_MODE l

    # --- apt ---
    if type -q apt
        __update_start apt
        if not sudo apt update >$tmp/apt-update.log 2>&1
            set -a fail "apt update (see $tmp/apt-update.log)"
            __update_end fail "apt update failed (see $tmp/apt-update.log)"
        end
        set -l pkgs (apt list --upgradable 2>/dev/null | string match -rv '^Listing' | string replace -r '/.*' '')
        if sudo apt upgrade -y >$tmp/apt-upgrade.log 2>&1
            sudo apt autoremove -y >$tmp/apt-autoremove.log 2>&1
            set -l removed (string replace -rf '^Removing (\S+) .*' '$1' <$tmp/apt-autoremove.log)
            set -l msg "nothing to upgrade"
            if test (count $pkgs) -gt 0
                set msg "upgraded "(count $pkgs)": $pkgs"
                set -a updated "apt ("(count $pkgs)"): $pkgs"
            end
            if test (count $removed) -gt 0
                set msg "$msg; removed "(count $removed)": $removed"
                set -a updated "apt autoremove ("(count $removed)"): $removed"
            end
            __update_end ok "apt: $msg"
        else
            set -a fail "apt upgrade (see $tmp/apt-upgrade.log)"
            __update_end fail "apt upgrade failed (see $tmp/apt-upgrade.log)"
        end
    end

    # --- brew ---
    if type -q brew
        __update_start brew
        brew update >$tmp/brew-update.log 2>&1
        set -l pkgs (brew outdated --quiet 2>/dev/null)
        if brew upgrade >$tmp/brew-upgrade.log 2>&1
            if test (count $pkgs) -gt 0
                set -a updated "brew ("(count $pkgs)"): $pkgs"
                __update_end ok "brew: upgraded "(count $pkgs)": $pkgs"
            else
                __update_end ok "brew: nothing to upgrade"
            end
        else
            set -a fail "brew upgrade (see $tmp/brew-upgrade.log)"
            __update_end fail "brew upgrade failed (see $tmp/brew-upgrade.log)"
        end
    end

    # --- uv tools ---
    if type -q uv
        __update_start "uv tools"
        if uv tool upgrade --all >$tmp/uv.log 2>&1
            set -l chg (grep -F -- '->' $tmp/uv.log | string trim)
            if test (count $chg) -gt 0
                set -a updated "uv tools: $chg"
                __update_end ok "uv tools: $chg"
            else
                __update_end ok "uv tools: nothing to upgrade"
            end
        else
            set -a fail "uv tool upgrade (see $tmp/uv.log)"
            __update_end fail "uv tool upgrade failed (see $tmp/uv.log)"
        end
    end

    # --- npm globals ---
    if type -q npm
        __update_start "npm globals"
        if npm update -g >$tmp/npm.log 2>&1
            set -l chg (grep -E '(changed|added|removed) [0-9]' $tmp/npm.log | string trim)
            if test (count $chg) -gt 0
                set -a updated "npm globals: $chg"
                __update_end ok "npm globals: $chg"
            else
                __update_end ok "npm globals: nothing to update"
            end
        else
            set -a fail "npm update -g (see $tmp/npm.log)"
            __update_end fail "npm update -g failed (see $tmp/npm.log)"
        end
    end

    # --- neovim plugins ---
    if type -q nvim
        __update_start "nvim plugins"
        if nvim --headless "+Lazy! update" +qa >$tmp/nvim.log 2>&1
            set -a updated "nvim: Lazy plugins updated"
            __update_end ok "nvim: Lazy plugins updated"
        else
            set -a fail "nvim Lazy update (see $tmp/nvim.log)"
            __update_end fail "nvim Lazy update failed (see $tmp/nvim.log)"
        end
    end

    # --- kitty (official installer into ~/.local/kitty.app) ---
    if test -d ~/.local/kitty.app
        __update_start kitty
        set -l have (~/.local/kitty.app/bin/kitty --version 2>/dev/null | string match -r '\d+\.\d+\.\d+')
        set -l want (curl -fsSL https://sw.kovidgoyal.net/kitty/current-version.txt 2>$tmp/kitty.log | string trim)
        if test -z "$want"
            set -a fail "kitty version check (see $tmp/kitty.log)"
            __update_end fail "kitty version check failed (see $tmp/kitty.log)"
        else if test "$have" != "$want"
            if curl -fsSL https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n >>$tmp/kitty.log 2>&1
                set -a updated "kitty: $have -> $want (restart kitty to use it)"
                __update_end ok "kitty: $have -> $want (restart kitty to use it)"
            else
                set -a fail "kitty install (see $tmp/kitty.log)"
                __update_end fail "kitty install failed (see $tmp/kitty.log)"
            end
        else
            __update_end ok "kitty: already at $have"
        end
    end

    # --- firmware (fwupd: UEFI dbx, drives, peripherals) ---
    set -l fw_reboot
    if type -q fwupdmgr; and type -q jq
        __update_start firmware
        # refresh exits non-zero when the metadata is already current.
        sudo fwupdmgr refresh >$tmp/fwupd.log 2>&1
        set -l json (fwupdmgr get-updates --json 2>>$tmp/fwupd.log)
        set -l pkgs (printf '%s\n' $json | jq -r '.Devices[]? | "\(.Name) \(.Version) -> \(.Releases[0].Version)"' 2>/dev/null)
        if test (count $pkgs) -gt 0
            set -l reboot (printf '%s\n' $json | jq -r '.Devices[]? | select(.Flags | index("needs-reboot")) | .Name' 2>/dev/null)
            if sudo fwupdmgr update -y --no-reboot-check >>$tmp/fwupd.log 2>&1
                set -a updated "firmware ("(count $pkgs)"): $pkgs"
                set fw_reboot $reboot
                __update_end ok "firmware: updated "(count $pkgs)": $pkgs"
            else
                set -a fail "fwupdmgr update (see $tmp/fwupd.log)"
                __update_end fail "fwupdmgr update failed (see $tmp/fwupd.log)"
            end
        else
            __update_end ok "firmware: no updates"
        end
    end

    # --- cleanup (podman leftovers every run; tool caches only when /home is full) ---
    # Override with `set -g __update_cleanup_threshold N` (percent of /home used).
    set -q __update_cleanup_threshold; or set -l __update_cleanup_threshold 85
    __update_start cleanup
    set -l cl_msgs
    set -l cl_failed 0

    # Podman: stopped containers and dangling images only. NEVER prune volumes
    # (`volume prune`, `system prune --volumes`): they hold the Anvil per-worktree
    # databases. NEVER `image prune -a`: it deletes the local empiria-claude* and
    # mnemosyne/mnemoboard* builds.
    if type -q podman
        if podman container prune -f >$tmp/podman-container.log 2>&1
            set -l n (count (string match -r '^[0-9a-f]{64}$' <$tmp/podman-container.log))
            set -a cl_msgs "podman: pruned $n container(s)"
        else
            set cl_failed 1
            set -a fail "podman container prune (see $tmp/podman-container.log)"
        end
        if podman image prune -f >$tmp/podman-image.log 2>&1
            set -l n (count (string match -r '^[0-9a-f]{64}$' <$tmp/podman-image.log))
            set -l size (string replace -rf '^Total reclaimed space:\s*(.*)' '$1' <$tmp/podman-image.log)
            set -l note "podman: pruned $n dangling image(s)"
            test -n "$size"; and set note "$note, reclaimed $size"
            set -a cl_msgs $note
        else
            set cl_failed 1
            set -a fail "podman image prune (see $tmp/podman-image.log)"
        end
    end
    set -l podman_msgs $cl_msgs

    # Caches: only when /home is over the threshold.
    set -l home_pct (__update_disk_pct)
    if test -z "$home_pct"
        set -a fail "cleanup: could not read /home usage"
        __update_end fail "cleanup: could not read /home usage"
    else if test $home_pct -le $__update_cleanup_threshold
        test (count $podman_msgs) -gt 0; and set -a updated "cleanup: "(string join '; ' $podman_msgs)
        set -a cl_msgs "caches left alone, /home at $home_pct% (threshold $__update_cleanup_threshold%)"
        if test $cl_failed -eq 0
            __update_end ok "cleanup: "(string join '; ' $cl_msgs)
        else
            __update_end fail "cleanup: podman prune failed (see $tmp/podman-*.log)"
        end
    else
        set -l freed
        # bytes used by a path (0 if it is missing)
        function __update_bytes --argument-names p
            if test (uname) = Darwin
                # BSD du has no -b; count KiB and scale.
                test -e "$p"; and math (du -sk "$p" 2>/dev/null | string split -f1 \t)'*1024'; or echo 0
            else
                test -e "$p"; and du -sb "$p" 2>/dev/null | string split -f1 \t; or echo 0
            end
        end
        function __update_human --argument-names b
            numfmt --to=iec --suffix=B $b 2>/dev/null; or echo "$b B"
        end

        if type -q npm
            set -l dir (npm config get cache 2>/dev/null)
            set -l before (__update_bytes $dir)
            if npm cache clean --force >$tmp/npm-cache.log 2>&1
                set -a freed "npm "(__update_human (math $before - (__update_bytes $dir)))
            else
                set cl_failed 1
                set -a fail "npm cache clean (see $tmp/npm-cache.log)"
            end
        end
        if type -q uv
            set -l dir (uv cache dir 2>/dev/null)
            set -l before (__update_bytes $dir)
            if uv cache clean >$tmp/uv-cache.log 2>&1
                set -a freed "uv "(__update_human (math $before - (__update_bytes $dir)))
            else
                set cl_failed 1
                set -a fail "uv cache clean (see $tmp/uv-cache.log)"
            end
        end
        if test -d ~/.cache/ms-playwright
            if pgrep -f playwright >/dev/null 2>&1
                set -a freed "playwright skipped (running)"
            else
                set -l before (__update_bytes ~/.cache/ms-playwright)
                if rm -rf ~/.cache/ms-playwright
                    set -a freed "playwright "(__update_human $before)
                else
                    set cl_failed 1
                    set -a fail "remove ~/.cache/ms-playwright"
                end
            end
        end
        functions -e __update_bytes __update_human

        set -l after_pct (__update_disk_pct)
        set -a cl_msgs "/home $home_pct% -> $after_pct%"
        test (count $freed) -gt 0; and set -a cl_msgs "freed: "(string join ', ' $freed)
        set -a updated "cleanup: "(string join '; ' $cl_msgs)
        if test $cl_failed -eq 0
            __update_end ok "cleanup: "(string join '; ' $cl_msgs)
        else
            __update_end fail "cleanup: some steps failed; "(string join '; ' $cl_msgs)
        end
    end

    # --- reboot / service-restart checks ---
    set -l reboot_pkgs
    if test -f /var/run/reboot-required.pkgs
        set reboot_pkgs (cat /var/run/reboot-required.pkgs)
    end

    set -l svcs
    if type -q needrestart
        __update_start "restart checks"
        set svcs (sudo needrestart -b 2>/dev/null | string replace -rf '^NEEDRESTART-SVC: ' '')
        __update_end ok "needrestart: "(count $svcs)" service(s) to restart"
    end

    # --- summary ---
    echo
    set_color -o; echo "── update summary ──"; set_color normal

    if test (count $updated) -gt 0
        set_color green; echo "Updated:"; set_color normal
        for u in $updated
            echo "  • $u"
        end
    else
        echo "Nothing needed updating."
    end

    if test (count $fail) -gt 0
        echo
        set_color -o red; echo "Problems:"; set_color normal
        for f in $fail
            echo "  ✗ $f"
        end
    end

    echo
    if test -f /var/run/reboot-required
        set_color -o yellow; echo "Reboot required."; set_color normal
        test (count $reboot_pkgs) -gt 0
        and echo "  from: $reboot_pkgs"
    else if test (count $fw_reboot) -eq 0
        echo "No reboot required."
    end
    if test (count $fw_reboot) -gt 0
        set_color -o yellow; echo "Reboot to finish firmware updates."; set_color normal
        echo "  for: $fw_reboot"
    end

    if test (count $svcs) -gt 0
        set_color -o yellow; echo "Services to restart:"; set_color normal
        for s in $svcs
            echo "  ↻ $s"
        end
        echo "  → run: sudo needrestart -r a"
    else if type -q needrestart
        echo "No services need restarting."
    end

    # Keep the logs only when something failed; otherwise clean up.
    if test (count $fail) -eq 0
        rm -rf $tmp
    else
        echo
        echo "Logs kept in $tmp"
    end
end
