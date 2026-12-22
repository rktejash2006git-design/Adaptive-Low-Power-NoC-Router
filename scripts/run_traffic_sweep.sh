#!/usr/bin/env bash

set -euo pipefail

cd "$HOME/Adaptive_NoC_Router"

for RATE in "$@"
do
    for VERSION in V0 V1
    do
        echo "================================"
        echo "$VERSION : $RATE% TRAFFIC"
        echo "================================"

        vvp synthesis/traffic/${VERSION}_traffic_sim \
            +RATE=$RATE \
            +SEED=12345 \
            +VCD=waveforms/traffic/${VERSION}_${RATE}.vcd \
            | tee reports/traffic/${VERSION}_${RATE}.txt

        grep -q "ALL TRAFFIC TESTS PASSED" \
            reports/traffic/${VERSION}_${RATE}.txt

        VERSION=$VERSION RATE=$RATE \
            sta -exit scripts/power_traffic.tcl \
            2>&1 | tee reports/power/${VERSION}_traffic_${RATE}.txt

        grep -Eq '^unannotated[[:space:]]+0[[:space:]]*$' \
            reports/power/${VERSION}_traffic_${RATE}.txt

        grep -q '^Total[[:space:]]' \
            reports/power/${VERSION}_traffic_${RATE}.txt

        echo "$VERSION at $RATE% completed"

    done

    diff -u \
        <(grep -E "Flits sent|Flits received|Throughput|Average latency|Maximum latency" reports/traffic/V0_${RATE}.txt) \
        <(grep -E "Flits sent|Flits received|Throughput|Average latency|Maximum latency" reports/traffic/V1_${RATE}.txt)

done

echo "ALL REQUESTED EXPERIMENTS COMPLETED"
