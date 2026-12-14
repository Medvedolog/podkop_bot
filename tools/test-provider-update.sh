#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
eval "$(sed -n '/^_provider_pkg_version() {/,/^_handle_bot() {/{ /^_handle_bot() {/!p; }' podkop_bot.sh)"
test "$(_provider_version_cmp 1.14.4-r9 1.14.4-r10)" = -1
test "$(_provider_version_cmp 2.0.0-1 2.0.0-r1)" = 0
test "$(_provider_version_cmp 1.14.5-r1 1.14.4-r90)" = 1
! _provider_version_valid '1.14.4-rx'
! _provider_version_valid "$(printf '1.14.4\nbad')"
command() { [ "$*" != '-v apk' ]; }
opkg() {
    case "$*" in
        'status forkop') printf 'Version: 2.0.0\nStatus: install ok installed\n' ;;
        'status sing-box-forkop') printf 'Version: 1.14.4-r1\nStatus: install ok installed\n' ;;
    esac
}
test "$(_provider_pkg_version sing-box-forkop)" = '1.14.4-r1'
cat() { printf '%s\n' base; }
_forkop2_official_origin() { return "${origin_status:-0}"; }
_forkop2_manifest() {
    case "$2" in
      forkop) printf '2.0.0|1.14.4-r1\n' ;;
      sing-box-forkop) printf '%s\n' "$manifest" ;;
    esac
}
manifest='1.14.4-r2|2.0.0'
test "$(_forkop2_update_plan)" = 'update|2.0.0|2.0.0|1.14.4-r1|1.14.4-r2|base'
manifest='1.14.4-r1|2.0.0'
case "$(_forkop2_update_plan)" in current\|*) ;; *) exit 1 ;; esac
manifest='1.14.4-r2|2.1.0'
case "$(_forkop2_update_plan)" in incompatible\|*) ;; *) exit 1 ;; esac
manifest=''
case "$(_forkop2_update_plan)" in unchecked\|*) ;; *) exit 1 ;; esac
manifest='1.14.4-r2|2.0.0'; origin_status=1
case "$(_forkop2_update_plan)" in manual\|*) ;; *) exit 1 ;; esac
_curl_via_best_socks() {
    case "$*" in
    *'/commits/v0.8.26') printf '{"sha":"aa66aa66aa66aa66aa66aa66aa66aa66aa66aa66"}\n' ;;
    *) return 2 ;;
    esac
}
test "$(_exp_update_commit v0.8.26)" = aa66aa66aa66aa66aa66aa66aa66aa66aa66aa66
! _exp_update_commit v0.8.26-r1
grep -Fq 'sh "$_upd_tmp" --release "$_release" </dev/null' podkop_bot.sh
grep -Fq 'sh "$_upd_tmp" --lang ru </dev/null' podkop_bot.sh
grep -Fq '_core_lock=/tmp/podkop_core_update.lock' podkop_bot.sh
printf '%s\n' 'provider update checks passed'
