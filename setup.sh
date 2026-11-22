#!/usr/bin/env bash
# setup.sh - kept so the old Quick Start still works.
# The real logic lives in 11-scripts/bootstrap.sh. Pass --install to install tools.
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/11-scripts/bootstrap.sh" "$@"
