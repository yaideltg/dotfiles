#!/usr/bin/env bash
# Usage:
#   guix-purge <package-or-expression> [options] [-- guix-build-options...]
#
# Examples:
#   guix-purge cp2k
#   guix-purge '(@ (custom cp2k) cp2k)'
#   guix-purge cp2k -L /other/channel
#   guix-purge cp2k --dry-run
#   guix-purge cp2k --scan-store --dry-run
#   guix-purge cp2k --yes --include-derivations
#   guix-purge cp2k --with-requisites --dry-run
#
# Default:
#   - resolves package output paths without building
#   - resolves source output paths without fetching/building
#   - deletes only existing store paths
#   - asks before deleting
#
# Notes:
#   --scan-store helps find older realized outputs with the same basename but
#   a different store hash than the current derivation.
#
#   --with-requisites is dangerous: it includes dependencies too. Always use
#   --dry-run first.

set -euo pipefail

CHANNEL_PATH="${GUIX_CHANNEL_PATH:-$HOME/Projects/guix-channel/}"

TARGET=""
EXPR_MODE="auto"
DRY_RUN=0
ASSUME_YES=0
INCLUDE_SOURCE=1
INCLUDE_DERIVATIONS=0
WITH_REQUISITES=0
SCAN_STORE=0
EXPLAIN=1
KEEP_GOING=1
NO_DEFAULT_LOAD_PATH=0

LOAD_PATH_SET=0
GUIX_ARGS=()

usage() {
    cat <<EOF_USAGE

Usage: guix-purge <package-or-expression> [options] [-- guix-build-options...]

Examples:
  guix-purge cp2k
  guix-purge '(@ (custom cp2k) cp2k)'
  guix-purge cp2k -L /other/channel
  guix-purge cp2k --dry-run
  guix-purge cp2k --scan-store --dry-run
  guix-purge cp2k --yes --include-derivations
  guix-purge cp2k --with-requisites --dry-run

Options:
  -L, --load-path DIR        Add Guix package module load path.
                             Defaults to: $CHANNEL_PATH

  -e, --expression           Treat target as a Guix Scheme expression.
                             Auto-enabled when target starts with '('.

  -n, --dry-run              Print what would be deleted, but do not delete.
  -y, --yes                  Do not ask for confirmation.

  --include-source           Include source output paths. Default.
  --no-source                Do not include source output paths.

  --include-derivations      Also attempt to delete generated .drv files.
                             Default is off.

  --scan-store               Search /gnu/store for existing paths whose
                             basenames match the package/source outputs
                             resolved from the current derivation. This helps
                             find older builds with different store hashes.

  --with-requisites          Also include requisites/dependencies of existing
                             target paths. Dangerous; use --dry-run first.

  --no-default-load-path     Do not add the default -L path.

  --no-explain               Do not print referrers when deletion fails.

  -h, --help                 Show this help.

Extra Guix build options:
  Put Guix-specific options after -- when ambiguous, e.g.

    guix-purge <package-name> -- --no-grafts --system=x86_64-linux

EOF_USAGE
}

die() {
    echo "error: $*" >&2
    exit 1
}

need_command() {
    command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

# Extract output store paths from a Guix/Nix derivation file without building it.
#
# The .drv format starts roughly as:
#   Derive([("out","/gnu/store/...", ...)], ...)
#
# We only parse the initial outputs list. This avoids accidentally collecting
# input derivations or other store references.
drv_outputs() {
    local drv="$1"

    awk '
      BEGIN { s = "" }
      { s = s $0 }
      END {
        sub(/^Derive\(\[/, "", s)

        # Output list ends before the first "],[".
        end = index(s, "],[")
        if (end == 0) {
          exit 0
        }

        out = substr(s, 1, end - 1)

        while (match(out, /\("[^"]+","\/gnu\/store\/[^"]+"/)) {
          t = substr(out, RSTART, RLENGTH)
          sub(/^\("[^"]+","/, "", t)
          sub(/"$/, "", t)
          print t
          out = substr(out, RSTART + RLENGTH)
        }
      }
    ' "$drv"
}

append_unique() {
    local path="$1"
    local reason="$2"

    [[ -n "$path" ]] || return 0

    if [[ -z "${SEEN[$path]+x}" ]]; then
        SEEN["$path"]="$reason"
        CANDIDATES+=("$path")
    fi
}

resolve_derivations() {
    local kind="$1"
    shift

    local -a cmd=(guix build -q -d "${GUIX_ARGS[@]}")

    if [[ "$kind" == "source" ]]; then
        cmd+=(-S)
    fi

    cmd+=("$@")

    "${cmd[@]}" | sed -n '/^\/gnu\/store\/.*\.drv$/p'
}

strip_store_hash() {
    local path="$1"
    local base

    base="$(basename "$path")"

    # Guix store item basenames normally look like:
    #   32-character-hash-name-version
    # If it does not match that shape, return the basename unchanged.
    if [[ "$base" =~ ^[0-9a-df-np-sv-z]{32}-(.+)$ ]]; then
        printf '%s\n' "${BASH_REMATCH[1]}"
    else
        printf '%s\n' "$base"
    fi
}

scan_store_for_matching_basenames() {
    local -a resolved_paths=("$@")
    local path suffix found

    [[ "${#resolved_paths[@]}" -gt 0 ]] || return 0

    echo "==> Scanning /gnu/store for existing paths with matching basenames..."

    for path in "${resolved_paths[@]}"; do
        suffix="$(strip_store_hash "$path")"
        [[ -n "$suffix" ]] || continue

        # Match any store hash with the same package/source basename. This is
        # intentionally broader than the current derivation hash so older
        # builds can be found too.
        while IFS= read -r found; do
            append_unique "$found" "store scan"
        done < <(find /gnu/store -maxdepth 1 -name "*-${suffix}" -print 2>/dev/null)
    done
}

refresh_existing_and_missing() {
    EXISTING=()
    MISSING=()

    local path
    for path in "${CANDIDATES[@]}"; do
        if [[ -e "$path" ]]; then
            EXISTING+=("$path")
        else
            MISSING+=("$path")
        fi
    done
}

explain_referrers() {
    local path="$1"
    local tmpfile

    [[ "$EXPLAIN" -eq 1 ]] || return 0

    tmpfile="/tmp/guix-purge-referrers.$$"

    echo
    echo "    Referrers keeping this path alive, if any:"
    if guix gc --referrers "$path" >"$tmpfile" 2>/dev/null; then
        if [[ -s "$tmpfile" ]]; then
            sed 's/^/      /' "$tmpfile"
        else
            echo "      none reported"
        fi
    else
        echo "      unable to query referrers"
    fi
    rm -f "$tmpfile"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;

        -n|--dry-run)
            DRY_RUN=1
            ;;

        -y|--yes|--force)
            ASSUME_YES=1
            ;;

        -e|--expression)
            EXPR_MODE=1
            ;;

        -L|--load-path)
            shift
            [[ $# -gt 0 ]] || die "-L/--load-path requires a directory"
            GUIX_ARGS+=(-L "$1")
            LOAD_PATH_SET=1
            ;;

        --load-path=*)
            GUIX_ARGS+=("$1")
            LOAD_PATH_SET=1
            ;;

        --include-source)
            INCLUDE_SOURCE=1
            ;;

        --no-source)
            INCLUDE_SOURCE=0
            ;;

        --include-derivations|--derivations)
            INCLUDE_DERIVATIONS=1
            ;;

        --scan-store)
            SCAN_STORE=1
            ;;

        --with-requisites)
            WITH_REQUISITES=1
            ;;

        --no-default-load-path)
            NO_DEFAULT_LOAD_PATH=1
            ;;

        --no-explain)
            EXPLAIN=0
            ;;

        --)
            shift
            GUIX_ARGS+=("$@")
            break
            ;;

        # Common Guix build options that take an argument.
        -s|--system|--target|--substitute-urls|-c|--cores|-M|--max-jobs)
            local_opt="$1"
            shift
            [[ $# -gt 0 ]] || die "$local_opt requires an argument"
            GUIX_ARGS+=("$local_opt" "$1")
            ;;

        --system=*|--target=*|--substitute-urls=*|--cores=*|--max-jobs=*)
            GUIX_ARGS+=("$1")
            ;;

        --no-grafts|--no-substitutes|--no-offload)
            GUIX_ARGS+=("$1")
            ;;

        -*)
            # Unknown option: pass through to guix build.
            GUIX_ARGS+=("$1")
            ;;

        *)
            if [[ -z "$TARGET" ]]; then
                TARGET="$1"
            else
                GUIX_ARGS+=("$1")
            fi
            ;;
    esac

    shift
done

[[ -n "$TARGET" ]] || {
    usage
    exit 1
}

need_command guix
need_command awk
need_command sed
need_command find
need_command basename

if [[ "$LOAD_PATH_SET" -eq 0 && "$NO_DEFAULT_LOAD_PATH" -eq 0 ]]; then
    GUIX_ARGS=(-L "$CHANNEL_PATH" "${GUIX_ARGS[@]}")
fi

if [[ "$EXPR_MODE" == "auto" ]]; then
    if [[ "$TARGET" == \(* ]]; then
        EXPR_MODE=1
    else
        EXPR_MODE=0
    fi
fi

SELECTOR=()
if [[ "$EXPR_MODE" -eq 1 ]]; then
    SELECTOR=(-e "$TARGET")
else
    SELECTOR=("$TARGET")
fi

declare -A SEEN=()
CANDIDATES=()
EXISTING=()
MISSING=()

SOURCE_TMP="/tmp/guix-purge-source.$$"
trap 'rm -f "$SOURCE_TMP" /tmp/guix-purge-referrers.$$' EXIT

echo "==> Target: $TARGET"
echo "==> Guix arguments: ${GUIX_ARGS[*]:-(none)}"
echo "==> Resolving package derivation without building..."

mapfile -t PKG_DRVS < <(resolve_derivations package "${SELECTOR[@]}")

if [[ "${#PKG_DRVS[@]}" -eq 0 ]]; then
    die "could not resolve package derivation"
fi

for drv in "${PKG_DRVS[@]}"; do
    echo "    package drv: $drv"

    if [[ "$INCLUDE_DERIVATIONS" -eq 1 ]]; then
        append_unique "$drv" "package derivation"
    fi

    while IFS= read -r out; do
        append_unique "$out" "package output"
    done < <(drv_outputs "$drv")
done

if [[ "$INCLUDE_SOURCE" -eq 1 ]]; then
    echo "==> Resolving source derivation without building/fetching..."

    if mapfile -t SRC_DRVS < <(resolve_derivations source "${SELECTOR[@]}" 2>"$SOURCE_TMP"); then
        for drv in "${SRC_DRVS[@]}"; do
            echo "    source drv: $drv"

            if [[ "$INCLUDE_DERIVATIONS" -eq 1 ]]; then
                append_unique "$drv" "source derivation"
            fi

            while IFS= read -r out; do
                append_unique "$out" "source output"
            done < <(drv_outputs "$drv")
        done
    else
        echo "    warning: source derivation could not be resolved"
        sed 's/^/      /' "$SOURCE_TMP" >&2 || true
    fi
fi

if [[ "${#CANDIDATES[@]}" -eq 0 ]]; then
    echo "==> Nothing resolved."
    exit 0
fi

if [[ "$SCAN_STORE" -eq 1 ]]; then
    # Keep a stable snapshot of the derivation-resolved paths. The scan may
    # append more candidates, and we do not want to iterate over a growing list.
    RESOLVED_BEFORE_SCAN=("${CANDIDATES[@]}")
    scan_store_for_matching_basenames "${RESOLVED_BEFORE_SCAN[@]}"
fi

refresh_existing_and_missing

if [[ "$WITH_REQUISITES" -eq 1 && "${#EXISTING[@]}" -gt 0 ]]; then
    echo "==> Expanding to requisites/dependencies..."

    ORIGINAL_EXISTING=("${EXISTING[@]}")

    for path in "${ORIGINAL_EXISTING[@]}"; do
        while IFS= read -r req; do
            append_unique "$req" "requisite"
        done < <(guix gc -R "$path" 2>/dev/null || true)
    done

    refresh_existing_and_missing
fi

echo
echo "==> Existing store items selected for deletion: ${#EXISTING[@]}"

for path in "${EXISTING[@]}"; do
    printf '    %-22s %s\n' "(${SEEN[$path]})" "$path"
done

if [[ "${#MISSING[@]}" -gt 0 ]]; then
    echo
    echo "==> Resolved but not present in the store, so skipped: ${#MISSING[@]}"
    for path in "${MISSING[@]}"; do
        printf '    %-22s %s\n' "(${SEEN[$path]})" "$path"
    done
fi

if [[ "${#EXISTING[@]}" -eq 0 ]]; then
    echo
    echo "==> Nothing to delete for the current derivation."
    echo "    The package recipe exists and Guix computed its would-be output paths,"
    echo "    but those exact outputs are not currently realized in /gnu/store."
    echo
    echo "    This usually means one of two things:"
    echo "      1. the package/source has not been built or fetched yet; or"
    echo "      2. an older build exists under a different store hash."
    echo
    echo "    To search for older realized outputs with the same basename, run:"
    echo "      guix-purge '$TARGET' --scan-store --dry-run"
    echo
    echo "    You can also inspect manually with:"
    echo "      ls -d /gnu/store/*-<name-version>* 2>/dev/null"
    exit 0
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo
    echo "==> Dry run only. No deletion performed."
    exit 0
fi

if [[ "$ASSUME_YES" -ne 1 ]]; then
    echo
    read -r -p "Proceed with guix gc -D on these paths? [y/N] " answer
    case "$answer" in
        y|Y|yes|YES)
            ;;
        *)
            echo "==> Aborted."
            exit 1
            ;;
    esac
fi

echo
echo "==> Deleting..."

status=0

if [[ "$KEEP_GOING" -eq 1 ]]; then
    for path in "${EXISTING[@]}"; do
        echo "    guix gc -D $path"
        if ! guix gc -D "$path"; then
            status=1
            echo "    warning: failed to delete $path"
            explain_referrers "$path"
        fi
    done
else
    guix gc -D "${EXISTING[@]}" || status=$?
fi

echo
if [[ "$status" -eq 0 ]]; then
    echo "==> Done."
else
    echo "==> Done with warnings."
    echo "    Some paths may still be live through profiles, generations, GC roots, or referrers."
fi

exit "$status"

