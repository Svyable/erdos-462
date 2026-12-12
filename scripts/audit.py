"""Fail closed on missing, duplicate, unexpected, or unapproved transitive axioms."""
import re
import sys
from pathlib import Path

EXPECTED = {
    "Erdos462GRH." + name for name in (
        "weight_nonneg", "mass_mono", "prime_weight", "mass_ge_one_of_prime_mem",
        "mass_of_count", "erdos_462_of_composites", "erdos_462_of_prime_supply",
        "semiprime_minFac", "semiprime_weight", "composite_mass_of_balanced_count",
        "erdos_462_composites_of_balanced_count", "erdos_462_of_balanced_count",
    )
}
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
ROW = re.compile(r"^'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)\s*$", re.M)

def validate(log):
    rows = ROW.findall(log)
    seen = set()
    for name, body in rows:
        if name in seen:
            raise ValueError(f"Duplicate audit: {name}")
        seen.add(name)
        axioms = {a.strip() for a in body.split(",") if a.strip()}
        if axioms - ALLOWED:
            raise ValueError(f"{name}: unexpected axioms {axioms - ALLOWED}")
    if seen != EXPECTED:
        raise ValueError(f"Audit coverage mismatch: missing={EXPECTED-seen}; extra={seen-EXPECTED}")

def self_test():
    valid = "\n".join(f"'{name}' depends on axioms: [propext, Classical.choice, Quot.sound]"
                      for name in sorted(EXPECTED))
    validate(valid)
    for bad in (valid.replace("propext", "sorryAx", 1),
                valid.split("\n", 1)[1],
                valid + "\n" + valid.split("\n")[0],
                valid + "\n'Unexpected' does not depend on any axioms",
                ""):
        try:
            validate(bad)
        except ValueError:
            continue
        raise AssertionError("Invalid audit accepted")

if __name__ == "__main__":
    self_test()
    if len(sys.argv) == 2:
        validate(Path(sys.argv[1]).read_text())
        print(f"PASS: {len(EXPECTED)} named theorems; transitive axioms allowlisted")
    else:
        print("PASS: adversarial audit parser tests")
