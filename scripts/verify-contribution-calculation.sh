#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"
run_demo_check feature/contribution-calculation node "$script_dir/../checks/contribution-calculation.js"
