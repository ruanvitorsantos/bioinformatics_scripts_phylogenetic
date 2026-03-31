#!/usr/bin/env python3
"""
BLAST Mismatch Tolerance Analysis
==================================
Description : Parses a BLASTn tabular output (outfmt 6) and reports statistics
              on sequence identity and mismatches. Useful for defining a
              similarity cutoff (tolerance) between two organisms based on
              empirical alignment data.

Input       : BLASTn results file in tabular format (outfmt 6)
              Column 3 = % identity | Column 5 = absolute mismatches
Usage       : python blast_mismatch_tolerance_analysis.py
Author      : Ruan Vitor Santos Silva | UFMG — Bioinformatics MSc
"""

import sys
import os

# ---------------------------------------------------------------------------
# USER PARAMETERS
# ---------------------------------------------------------------------------
BLAST_RESULTS = "your_blastn_results.tsv"    # outfmt 6 file
# ---------------------------------------------------------------------------

identities = []
mismatches = []

try:
    with open(BLAST_RESULTS, "r") as f:
        for line in f:
            cols = line.strip().split("\t")
            if len(cols) >= 5:
                identities.append(float(cols[2]))   # column 3: % identity
                mismatches.append(int(cols[4]))     # column 5: absolute mismatches

    if identities:
        avg_id  = sum(identities) / len(identities)
        avg_mm  = sum(mismatches) / len(mismatches)
        print("\n" + "=" * 55)
        print("  MISMATCH TOLERANCE ANALYSIS")
        print("=" * 55)
        print(f"  Hits analysed           : {len(identities)}")
        print(f"  Highest identity        : {max(identities):.2f}%")
        print(f"  Lowest  identity        : {min(identities):.2f}%")
        print(f"  Mean identity           : {avg_id:.2f}%")
        print("-" * 55)
        print(f"  Max mismatches per hit  : {max(mismatches)}")
        print(f"  Mean mismatches per hit : {avg_mm:.1f}")
        print("=" * 55 + "\n")
    else:
        print("No hits found in the BLAST results file.")

except FileNotFoundError:
    print(f"\nError: file '{BLAST_RESULTS}' not found.")
    print("Make sure BLAST has finished running before executing this script.\n")
    sys.exit(1)
