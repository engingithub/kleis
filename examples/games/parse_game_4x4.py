#!/usr/bin/env python3
"""Parse Tak 4x4 PTN game notation into cell indices and board state."""

import sys
import re

# Coordinate system for 4x4:
#   cell = file * 4 + rank_idx
#   Files: a=0, b=1, c=2, d=3
#   Ranks: 1→0, 2→1, 3→2, 4→3
#
#   Board layout (cell indices):
#        col0(a) col1(b) col2(c) col3(d)
#   row0:   0       4       8      12     ← rank 1 (South in Tiltak)
#   row1:   1       5       9      13     ← rank 2
#   row2:   2       6      10      14     ← rank 3
#   row3:   3       7      11      15     ← rank 4 (North in Tiltak)
#
# Tiltak PTN: rank 1 = bottom, rank 4 = top
# Internal: rank_idx 0 = row 0, rank_idx 3 = row 3

FILE_MAP = {'a': 0, 'b': 1, 'c': 2, 'd': 3}
BOARD_SIZE = 4
DIR_MAP = {'+': ('North/+1', +1), '-': ('South/-1', -1), '<': ('West/-4', -4), '>': ('East/+4', +4)}

def sq_to_cell(sq):
    f = FILE_MAP[sq[0]]
    r = int(sq[1]) - 1
    return f * BOARD_SIZE + r

def cell_to_sq(cell):
    f = cell // BOARD_SIZE
    r = cell % BOARD_SIZE
    return "abcd"[f] + str(r + 1)

def cell_info(cell):
    f = cell // BOARD_SIZE
    r = cell % BOARD_SIZE
    edges = []
    if r == 0: edges.append("S-edge")
    if r == BOARD_SIZE - 1: edges.append("N-edge")
    if f == 0: edges.append("W-edge")
    if f == BOARD_SIZE - 1: edges.append("E-edge")
    edge_str = f" [{','.join(edges)}]" if edges else ""
    return f"cell {cell:2d} (col {f}, row {r}){edge_str}"

# Road masks for 4x4:
# Columns: col0=[0,4,8,12], col1=[1,5,9,13], col2=[2,6,10,14], col3=[3,7,11,15]
# Rows:    row0=[0,1,2,3],  row1=[4,5,6,7],  row2=[8,9,10,11], row3=[12,13,14,15]
ROAD_MASKS = [
    [0, 4, 8, 12],   # col 0
    [1, 5, 9, 13],   # col 1
    [2, 6, 10, 14],  # col 2
    [3, 7, 11, 15],  # col 3
    [0, 1, 2, 3],    # row 0 (a-file cells)
    [4, 5, 6, 7],    # row 1 (b-file cells)
    [8, 9, 10, 11],  # row 2 (c-file cells)
    [12, 13, 14, 15], # row 3 (d-file cells)
]

def parse_move(token, color):
    token = re.sub(r'^\d+\.', '', token)
    if not token:
        return None, None, None

    piece = "flat"
    if token[0] == 'C':
        piece = "CAP"
        token = token[1:]
    elif token[0] == 'S':
        piece = "WALL"
        token = token[1:]

    count = ""
    if token[0].isdigit():
        count = token[0]
        token = token[1:]

    if len(token) < 2 or token[0] not in FILE_MAP or not token[1].isdigit():
        return f"??? ({token})", None, None

    sq = token[0:2]
    cell = sq_to_cell(sq)
    rest = token[2:]

    if not rest:
        return f"{color:5s} places {piece:4s} at {sq} = {cell_info(cell)}", cell, "place"
    else:
        direction_char = rest[0]
        drops = rest[1:] if len(rest) > 1 else "1"
        dir_name, step = DIR_MAP.get(direction_char, ("?", 0))
        n = len(drops) if drops else 1
        tgt = cell + step * n
        prefix = f"{count}x " if count else ""
        return f"{color:5s} moves {prefix}{sq}({cell}) {dir_name} → {cell_to_sq(tgt)}({tgt})  drops={drops}", cell, "move"

def analyze_road_progress(surface):
    """Check road progress for each player on all 8 masks."""
    for player, name in [(1, "White"), (-1, "Black")]:
        print(f"\n  {name} road progress:")
        best_count = 0
        best_mask = -1
        for i, mask in enumerate(ROAD_MASKS):
            count = sum(1 for c in mask if surface[c] == player)
            if count > 0:
                mask_type = f"col {i}" if i < 4 else f"row {i-4}"
                cells_owned = [c for c in mask if surface[c] == player]
                cells_empty = [c for c in mask if surface[c] == 0]
                cells_blocked = [c for c in mask if surface[c] not in (0, player)]
                status = ""
                if len(cells_blocked) > 0:
                    status = " [BLOCKED]"
                elif count == 3:
                    status = f" [BRIDGE → {cell_to_sq(cells_empty[0])}]"
                print(f"    mask {i} ({mask_type}): {count}/4 owned={[cell_to_sq(c) for c in cells_owned]}, "
                      f"empty={[cell_to_sq(c) for c in cells_empty]}{status}")
                if count > best_count:
                    best_count = count
                    best_mask = i

def parse_game(game_str):
    match = re.search(r'\d+\.\S+', game_str)
    if not match:
        print("No moves found")
        return

    moves_str = game_str[match.start():]
    moves_str = re.sub(r'\s*(Result|Score|F₄|F₅|Tiltak).*', '', moves_str)

    tokens = moves_str.split()
    
    surface = [0] * 16
    ply = 0
    
    print(f"\n{'Ply':>3} {'PTN':<10} {'Description'}")
    print("-" * 75)
    
    for token in tokens:
        if re.match(r'^\d+\.$', token):
            continue
        
        clean = re.sub(r'^\d+\.', '', token)
        if not clean:
            continue

        ply += 1
        # First move rule: White places Black's piece, Black places White's piece
        if ply <= 2:
            actual_color = "Black" if ply == 1 else "White"
            color_val = -1 if ply == 1 else 1
        else:
            actual_color = "White" if ply % 2 == 1 else "Black"
            color_val = 1 if ply % 2 == 1 else -1
        
        desc, cell, move_type = parse_move(token, actual_color)
        if desc:
            print(f"{ply:3d} {token:<10} {desc}")
            if move_type == "place" and cell is not None:
                surface[cell] = color_val

    print("\n" + "=" * 75)
    print("FINAL BOARD STATE:")
    print_board(surface)
    analyze_road_progress(surface)

def print_board(surface):
    symbols = {0: '.', 1: 'W', -1: 'B', 2: 'w', -2: 'b'}
    print("\n       a    b    c    d")
    for r in range(BOARD_SIZE-1, -1, -1):
        row_str = f"  {r+1}  "
        for f in range(BOARD_SIZE):
            cell = f * BOARD_SIZE + r
            s = symbols.get(surface[cell], '?')
            row_str += f" {s:^3} "
        print(row_str)
    print(f"       a    b    c    d")
    print(f"  (W=White flat, B=Black flat, .=empty)")

if __name__ == "__main__":
    if len(sys.argv) > 1:
        game = " ".join(sys.argv[1:])
    else:
        game = input("Paste game: ")
    
    parse_game(game)
