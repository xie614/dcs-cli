#!/bin/sh

# SPDX-License-Identifier: MIT

set -e -u

cd "${0%/*}/.."

echo 1..1
status=0
err=$(python3 - example 2>&1 >/dev/null <<'PY'
from unittest.mock import patch

from lib import cli

event = (
    '{"Type":"speedbump","Message":"stopped after 10s",'
    '"Query":"q=example&literal=0","ContinuationToken":"dummy"}'
)
with patch.object(cli, 'wget_events', return_value=[event]):
    cli.main()
PY
) || status=$?
sed -e 's/^/# /' <<EOF
$err
EOF
test "$status" -eq 1
test "$err" = 'DCS error: stopped after 10s'
echo 'ok 1'

# vim:ts=4 sts=4 sw=4 et ft=sh
