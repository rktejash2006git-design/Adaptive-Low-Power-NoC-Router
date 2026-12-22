import sys
from collections import Counter

filename = sys.argv[1]

required = {
    "clk", "rst_n", "empty", "in_valid",
    "bypass_enable", "bypass_attempt",
    "bypass_fire", "push", "pop"
}

scopes = []
signals = {}

with open(filename) as f:

    # Read VCD signal definitions
    for line in f:
        p = line.split()

        if not p:
            continue

        if p[0] == "$scope":
            scopes.append(p[2])

        elif p[0] == "$upscope":
            scopes.pop()

        elif p[0] == "$var":
            path = ".".join(scopes)
            signals.setdefault(path, {})[p[4]] = p[3]

        elif p[0] == "$enddefinitions":
            break

    ports = {
        path: sig
        for path, sig in signals.items()
        if required.issubset(sig)
    }

    if len(ports) != 5:
        sys.exit(
            f"Expected 5 FIFO scopes, found {len(ports)}: "
            f"{list(ports)}"
        )

    counts = {path: Counter() for path in ports}
    tracked = {
        sig[name]
        for sig in ports.values()
        for name in required
    }

    state = {}
    changes = {}

    def sample():
        for path, sig in ports.items():

            clk = sig["clk"]

            if state.get(clk) != "0":
                continue

            if changes.get(clk) != "1":
                continue

            if state.get(sig["rst_n"]) != "1":
                continue

            c = counts[path]

            def active(name):
                return state.get(sig[name]) == "1"

            if any(state.get(sig[n]) not in ("0", "1")
                   for n in required):
                c["Unknown samples"] += 1
                continue

            c["Cycles"] += 1

            if active("bypass_attempt"):
                c["Attempts"] += 1

                if active("bypass_fire"):
                    c["Successful"] += 1
                else:
                    c["Failed"] += 1

            if active("push"):
                c["FIFO writes"] += 1

            if active("pop"):
                c["FIFO reads"] += 1

            if not active("bypass_enable"):
                c["Disabled cycles"] += 1

                if active("empty") and active("in_valid"):
                    c["Suppressed attempts"] += 1

        state.update(changes)
        changes.clear()

    # Sample signals immediately before rising clock edges
    for line in f:
        line = line.strip()

        if not line:
            continue

        if line.startswith("#"):
            sample()

        elif line[0] in "01xzXZ":
            identifier = line[1:]

            if identifier in tracked:
                changes[identifier] = line[0].lower()

    sample()

total = Counter()

print("=" * 45)
print("ADAPTIVE BYPASS ACTIVITY REPORT")
print("=" * 45)

for path, c in sorted(counts.items()):
    print("\nPORT:", path)

    for key in [
        "Cycles", "Attempts", "Successful", "Failed",
        "FIFO writes", "FIFO reads", "Disabled cycles",
        "Suppressed attempts", "Unknown samples"
    ]:
        print(f"{key:24s}: {c[key]}")

    total.update(c)

print("\n" + "=" * 45)
print("TOTAL ROUTER ACTIVITY")
print("=" * 45)

for key in [
    "Cycles", "Attempts", "Successful", "Failed",
    "FIFO writes", "FIFO reads", "Disabled cycles",
    "Suppressed attempts", "Unknown samples"
]:
    print(f"{key:24s}: {total[key]}")

attempts = total["Attempts"]

if attempts:
    efficiency = 100 * total["Successful"] / attempts
    print(f"Bypass success rate     : {efficiency:.2f}%")

print("=" * 45)
