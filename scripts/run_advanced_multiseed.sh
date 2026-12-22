#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

for SEED in 54321 2026
do
    for VERSION in V0 V3 G01 G02
    do
        case "$VERSION" in
            V0) TOP=noc_router ;;
            *)  TOP=noc_router_v2 ;;
        esac

        for MODE in 0 1 2
        do
            NAME="${VERSION}_mode${MODE}_seed${SEED}"

            echo "================================"
            echo "$NAME"
            echo "================================"

            vvp synthesis/advanced/${VERSION}_advanced_sim \
                +MODE=$MODE \
                +RATE=25 \
                +STALL=20 \
                +SEED=$SEED \
                +VCD=waveforms/advanced/${NAME}.vcd \
                | tee reports/advanced/${NAME}.txt

            grep -q "ALL ADVANCED TESTS PASSED" \
                reports/advanced/${NAME}.txt

            VERSION=$VERSION MODE=$MODE TOP=$TOP SEED=$SEED \
                sta -exit scripts/power_advanced_multiseed.tcl \
                2>&1 | tee reports/advanced/${NAME}_power.txt

            grep -Eq '^[[:space:]]*unannotated[[:space:]]+0[[:space:]]*$' \
                reports/advanced/${NAME}_power.txt

        done
    done
done

echo "ALL MULTI-SEED EXPERIMENTS COMPLETED"
