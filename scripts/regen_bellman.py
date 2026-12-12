#!/usr/bin/env python3
"""Regenerate tak4_bellman_k{N}.kleis and tak4_bellman_k{N}_record.kleis files.

Reads pre-computed simplify output files and generates the Kleis files.

Usage: python3 regen_bellman.py <N> <place_output> <spread_output> <full_output> <place_nodes> <spread_nodes> <full_nodes> <place_input_nodes> <spread_input_nodes> <full_input_nodes>
"""
import sys
import re
import os

IMPORT_LINE = 'import "/Users/eatik_1/git/cee/kleis/examples/games/tak4_full_semantics.kleis"'
GAMES_DIR = '/Users/eatik_1/git/cee/kleis/examples/games'

def extract_body_with_skolems(filepath, define_name):
    """Extract expression body and wrap with existential quantifiers."""
    with open(filepath, 'r') as f:
        lines = f.readlines()

    witnesses = []
    body_start = None
    in_witnesses = False
    for i, line in enumerate(lines):
        if line.strip() == "Skolem witnesses:":
            in_witnesses = True
            continue
        if in_witnesses:
            if line.strip() == "":
                body_start = i + 1
                break
            m = re.match(r'\s+\S+\s+→\s+(\S+)', line)
            if m:
                witnesses.append(m.group(1))

    if body_start is None:
        for i, line in enumerate(lines):
            if i > 0 and line.strip() == "":
                body_start = i + 1
                break
        if body_start is None:
            body_start = 1

    body = ''.join(lines[body_start:]).rstrip()
    existentials = ''.join(f'∃({w} : ℤ). ' for w in witnesses)
    return f'define {define_name} = {existentials}{body}'


def main():
    if len(sys.argv) != 11:
        print("Usage: regen_bellman.py N place_file spread_file full_file place_nodes spread_nodes full_nodes place_in spread_in full_in", file=sys.stderr)
        sys.exit(1)

    n = int(sys.argv[1])
    place_file = sys.argv[2]
    spread_file = sys.argv[3]
    full_file = sys.argv[4]
    place_nodes = sys.argv[5]
    spread_nodes = sys.argv[6]
    full_nodes = sys.argv[7]
    place_in = sys.argv[8]
    spread_in = sys.argv[9]
    full_in = sys.argv[10]

    # Generate chunked file (tak4_bellman_k{N}.kleis)
    place_define = extract_body_with_skolems(place_file, f'K{n}_place_simplified')
    spread_define = extract_body_with_skolems(spread_file, f'K{n}_spread_simplified')

    chunked_path = os.path.join(GAMES_DIR, f'tak4_bellman_k{n}.kleis')
    with open(chunked_path, 'w') as f:
        f.write(f'{IMPORT_LINE}\n\n')
        f.write(f'// K{n}_place simplified: {place_nodes} nodes (from {place_in})\n')
        f.write(f'{place_define}\n\n')
        f.write(f'// K{n}_spread simplified: {spread_nodes} nodes (from {spread_in})\n')
        f.write(f'{spread_define}\n\n')
        f.write(f'// K{n} simplified (place ∨ spread): {full_nodes} nodes combined\n')
        f.write(f'define K{n}_simplified = K{n}_place_simplified ∨ K{n}_spread_simplified\n')

    # Generate record file (tak4_bellman_k{N}_record.kleis)
    full_define = extract_body_with_skolems(full_file, f'K{n}_simplified')

    record_path = os.path.join(GAMES_DIR, f'tak4_bellman_k{n}_record.kleis')
    with open(record_path, 'w') as f:
        f.write(f'{IMPORT_LINE}\n\n')
        f.write(f'// K{n}_full simplified: {full_nodes} nodes (from {full_in})\n')
        f.write(f'{full_define}\n')

    print(f'K{n}: place={place_nodes}, spread={spread_nodes}, full={full_nodes}  [written]')


if __name__ == '__main__':
    main()
