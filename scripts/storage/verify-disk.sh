#!/bin/bash

set -euo pipefail

export PATH="$PATH:/usr/sbin:/sbin"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
