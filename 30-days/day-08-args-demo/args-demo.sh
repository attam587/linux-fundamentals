#!/usr/bin/env bash
#
# Day 08 – Args Demo
# Shows how to parse command line flags with getopts and case, using a
# pretend deploy command. It only prints what it would do.
#
# Usage: ./args-demo.sh [-e env] [-r replicas] [-t tag]... [-n] [-v] app

set -euo pipefail

# Defaults, used when a flag is not given
ENVIRONMENT="dev"
REPLICAS=1
DRY_RUN=false
VERBOSE=0
TAGS=()

usage() {
  cat <<HELP
Usage: $0 [-e env] [-r replicas] [-t tag]... [-n] [-v] app
  -e  environment: dev, staging or prod (default: dev)
  -r  number of replicas, 1 to 99 (default: 1)
  -t  tag to add, can be used more than once
  -n  dry run
  -v  verbose, use -vv for more detail
  -h, --help  show this help
HELP
}

# Errors go to stderr, so they don't mix with normal output
fail() {
  echo "Error: $1" >&2
  echo "Try '$0 -h' for help" >&2
  exit 2
}

# In ":e:r:t:nvh-:" the leading ":" lets us print our own error messages.
# A ":" after a letter means that flag needs a value.
# "-:" is a small trick to catch --help, because getopts has no long options.
while getopts ":e:r:t:nvh-:" opt; do
  case "$opt" in
    e) ENVIRONMENT="$OPTARG" ;;
    r) REPLICAS="$OPTARG" ;;
    t) TAGS+=("$OPTARG") ;;
    n) DRY_RUN=true ;;
    v) VERBOSE=$((VERBOSE + 1)) ;;
    h) usage; exit 0 ;;
    -)
      case "$OPTARG" in
        help) usage; exit 0 ;;
        *) fail "unknown option --$OPTARG" ;;
      esac
      ;;
    :) fail "option -$OPTARG needs a value" ;;
    \?) fail "unknown option -$OPTARG" ;;
  esac
done

# Remove the parsed flags, so $1 is now the first normal argument
shift $((OPTIND - 1))

[[ $# -ge 1 ]] || fail "app name is missing"
[[ $# -eq 1 ]] || fail "expected one app name, got $#: $* (flags go before the app name)"
APP="$1"

# getopts only splits the flags. Checking the values is our job.
[[ -n "$APP" ]] || fail "app name is empty"

case "$ENVIRONMENT" in
  dev | staging | prod) ;;
  *) fail "environment must be dev, staging or prod, got '$ENVIRONMENT'" ;;
esac

[[ "$REPLICAS" =~ ^[1-9][0-9]?$ ]] || fail "replicas must be a number from 1 to 99, got '$REPLICAS'"

echo "App:         $APP"
echo "Environment: $ENVIRONMENT"
echo "Replicas:    $REPLICAS"
echo "Dry run:     $DRY_RUN"
if [[ ${#TAGS[@]} -gt 0 ]]; then
  echo "Tags:        ${TAGS[*]}"
else
  echo "Tags:        none"
fi

if [[ $VERBOSE -ge 1 ]]; then
  echo
  echo "[verbose] level $VERBOSE, getopts read $((OPTIND - 1)) argument(s) before the app name"
fi
if [[ $VERBOSE -ge 2 ]]; then
  echo "[verbose] bash version $BASH_VERSION"
fi

echo
if [[ "$DRY_RUN" == true ]]; then
  echo "Dry run: would deploy $APP to $ENVIRONMENT"
else
  echo "Demo only: this is where $APP would be deployed to $ENVIRONMENT"
fi
