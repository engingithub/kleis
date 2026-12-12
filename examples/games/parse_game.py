#!/usr/bin/env python3
"""Parse Tak PTN game notation into cell indices and board state."""

import sys
import re

# Coordinate system (from tak5-coordinates.mdc):
#   cell = file * 5 + rank_idx
#   Files: a=0, b=1, c=2, d=3, e=4
#   Ranks: 1→0, 2→1, 3→2, 4→3, 5→4
#   North edge: rank_idx 0. South edge: rank_idx 4.
#   West edge: file 0. East edge: file 4.

FILE_MAP = {'a': 0, 'b': 1, 'c': 2, 'd': 3, 'e': 4}
DIR_MAP = {'+': ('South', +1), '-': ('North', -1), '<': ('West', -5), '>': ('East', +5)}

def sq_to_cell(sq):
    f = FILE_MAP[sq[0]]
    r = int(sq[1]) - 1
    return f * 5 + r

def cell_to_sq(cell):
    f = cell // 5
    r = cell % 5
    return "abcde"[f] + str(r + 1)

def cell_info(cell):
    f = cell // 5
    r = cell % 5
    edges = []
    if r == 0: edges.append("N")
    if r == 4: edges.append("S")
    if f == 0: edges.append("W")
    if f == 4: edges.append("E")
    edge_str = f" [{','.join(edges)} edge]" if edges else ""
    return f"cell {cell:2d} (file {f}, rank {r}){edge_str}"

def parse_move(token, color):
    """Parse a single PTN move token. Returns description string."""
    # Strip move number prefix (e.g., "1." or "10.")
    token = re.sub(r'^\d+\.', '', token)
    if not token:
        return None

    # Detect piece prefix
    piece = "flat"
    if token[0] == 'C':
        piece = "CAP"
        token = token[1:]
    elif token[0] == 'S':
        piece = "WALL"
        token = token[1:]

    # Detect stack count prefix (e.g., "2c4>11")
    count = ""
    if token[0].isdigit():
        count = token[0]
        token = token[1:]

    # Square is next 2 chars
    if len(token) < 2 or token[0] not in FILE_MAP or not token[1].isdigit():
        return f"??? ({token})"

    sq = token[0:2]
    cell = sq_to_cell(sq)
    rest = token[2:]

    if not rest:
        # Simple placement
        return f"{color:5s} places {piece:4s} at {sq} = {cell_info(cell)}"
    else:
        # Movement
        direction_char = rest[0]
        drops = rest[1:] if len(rest) > 1 else "1"
        dir_name, step = DIR_MAP.get(direction_char, ("?", 0))
        n = len(drops) if drops else 1
        tgt = cell + step * n
        prefix = f"{count}x " if count else ""
        return f"{color:5s} moves {prefix}{sq}({cell}) {dir_name}({direction_char}) → {cell_to_sq(tgt)}({tgt})  drops={drops}"

def parse_game(game_str):
    """Parse a full game string."""
    # Extract just the moves part
    match = re.search(r'\d+\.\S+', game_str)
    if not match:
        print("No moves found")
        return

    moves_str = game_str[match.start():]
    # Remove result annotations
    moves_str = re.sub(r'\s*(Result|Score|F₅|Tiltak).*', '', moves_str)

    tokens = moves_str.split()
    
    surface = [0] * 25  # Track board state
    ply = 0
    
    print(f"{'Ply':>3} {'PTN':<10} {'Description'}")
    print("-" * 70)
    
    for token in tokens:
        # Skip pure move numbers
        if re.match(r'^\d+\.$', token):
            continue
        
        # Handle "1.a5" format (number attached to move)
        clean = re.sub(r'^\d+\.', '', token)
        if not clean:
            continue

        ply += 1
        color = "White" if ply % 2 == 1 else "Black"
        
        desc = parse_move(token, color)
        if desc:
            print(f"{ply:3d} {token:<10} {desc}")

    print()
    print("Board after game (from moves above):")
    print_board_legend()

def print_board_legend():
    print()
    print("        file 0(a)  file 1(b)  file 2(c)  file 3(d)  file 4(e)")
    print(f"rank 0(1):  0          5         10         15         20       ← NORTH")
    print(f"rank 1(2):  1          6         11         16         21")
    print(f"rank 2(3):  2          7         12         17         22")
    print(f"rank 3(4):  3          8         13         18         23")
    print(f"rank 4(5):  4          9         14         19         24       ← SOUTH")
    print(f"            ↑                                           ↑")
    print(f"          WEST                                        EAST")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        game = " ".join(sys.argv[1:])
    else:
        game = input("Paste game: ")
    
    parse_game(game)
