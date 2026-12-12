#!/usr/bin/env python3
"""Trace the failing games to understand what measure is missing."""
WIN_MASKS = [7, 56, 448, 73, 146, 292, 273, 84]
SQUARES = ["a3", "b3", "c3", "a2", "b2", "c2", "a1", "b1", "c1"]
DENSITY = [3, 2, 3, 2, 4, 2, 3, 2, 3]

def bit(x, i): return (x >> i) & 1
def popcount(x): return bin(x & 0x1FF).count('1')

def win_contrib(cell, my, their):
    count = 0
    for mask in WIN_MASKS:
        if bit(mask, cell) == 1:
            if popcount(mask & my) == 2 and (mask & their) == 0:
                count += 1
    return count

def block_contrib(cell, my, their):
    count = 0
    for mask in WIN_MASKS:
        if bit(mask, cell) == 1:
            if popcount(mask & their) == 2 and (mask & my) == 0:
                count += 1
    return count

def fork_contrib(cell, my, their):
    count = 0
    for mask in WIN_MASKS:
        if bit(mask, cell) == 1:
            if popcount(mask & my) == 1 and (mask & their) == 0:
                count += 1
    return count

def is_empty(cell, bx, bo): return bit(bx, cell) == 0 and bit(bo, cell) == 0

def feedback_law(my_board, their_board):
    occupied = my_board | their_board
    for i in range(9):
        if bit(occupied, i) == 0 and win_contrib(i, my_board, their_board) >= 1:
            return i, "WIN"
    for i in range(9):
        if bit(occupied, i) == 0 and block_contrib(i, my_board, their_board) >= 1:
            return i, "BLOCK"
    for i in range(9):
        if bit(occupied, i) == 0 and fork_contrib(i, my_board, their_board) >= 2:
            return i, "FORK"
    best_cell = -1
    best_density = -1
    for i in range(9):
        if bit(occupied, i) == 0 and DENSITY[i] > best_density:
            best_density = DENSITY[i]
            best_cell = i
    return best_cell, "DENSITY"

def minimax(bx, bo, is_x_turn):
    for mask in WIN_MASKS:
        if (mask & bx) == mask: return 10
        if (mask & bo) == mask: return -10
    if popcount(bx | bo) == 9: return 0
    occupied = bx | bo
    if is_x_turn:
        best = -100
        for i in range(9):
            if bit(occupied, i) == 0:
                best = max(best, minimax(bx | (1 << i), bo, False))
        return best
    else:
        best = 100
        for i in range(9):
            if bit(occupied, i) == 0:
                best = min(best, minimax(bx, bo | (1 << i), True))
        return best

def minimax_move(bx, bo, side):
    occupied = bx | bo
    if side == 1:
        best_val = -100
        best_move = -1
        for i in range(9):
            if bit(occupied, i) == 0:
                val = minimax(bx | (1 << i), bo, False)
                if val > best_val:
                    best_val = val
                    best_move = i
        return best_move
    else:
        best_val = 100
        best_move = -1
        for i in range(9):
            if bit(occupied, i) == 0:
                val = minimax(bx, bo | (1 << i), True)
                if val < best_val:
                    best_val = val
                    best_move = i
        return best_move

def print_board(bx, bo):
    for row in range(3):
        cells = []
        for col in range(3):
            i = row * 3 + col
            if bit(bx, i): cells.append("X")
            elif bit(bo, i): cells.append("O")
            else: cells.append(".")
        print(f"    {' '.join(cells)}")

def trace_game(title, kleis_side, initial_bx=0, initial_bo=0):
    print(f"\n{'='*50}")
    print(f"  {title}")
    print(f"  Kleis plays {'X' if kleis_side == 1 else 'O'}")
    print(f"{'='*50}")
    bx, bo = initial_bx, initial_bo
    move_count = popcount(bx | bo)
    turn = 1 if move_count % 2 == 0 else -1

    if move_count > 0:
        print(f"\n  Initial position:")
        print_board(bx, bo)

    while True:
        for mask in WIN_MASKS:
            if (mask & bx) == mask:
                print(f"\n  >>> X WINS <<<")
                return
            if (mask & bo) == mask:
                print(f"\n  >>> O WINS <<<")
                return
        if popcount(bx | bo) == 9:
            print(f"\n  >>> DRAW <<<")
            return

        move_count += 1
        if turn == kleis_side:
            if kleis_side == 1:
                cell, reason = feedback_law(bx, bo)
            else:
                cell, reason = feedback_law(bo, bx)
            player = "Kleis"
            print(f"\n  Move {move_count}: Kleis ({['X','O'][(kleis_side==-1)*1]}) "
                  f"plays {SQUARES[cell]} (cell {cell}) [{reason}]")
        else:
            cell = minimax_move(bx, bo, turn)
            player = "Engine"
            print(f"\n  Move {move_count}: Engine ({['X','O'][(turn==-1)*1]}) "
                  f"plays {SQUARES[cell]} (cell {cell})")

        if turn == 1:
            bx |= (1 << cell)
        else:
            bo |= (1 << cell)
        print_board(bx, bo)
        turn = -turn

# Failing game 1: Kleis=O, engine opens at b1 (cell 7)
trace_game("FAILURE 1: Engine opens b1 (cell 7)", kleis_side=-1, initial_bx=(1<<7), initial_bo=0)

# Failing game 2: Kleis=O, engine opens at c1 (cell 8)
trace_game("FAILURE 2: Engine opens c1 (cell 8)", kleis_side=-1, initial_bx=(1<<8), initial_bo=0)

# Failing game 3: Kleis=X opens at b3 (cell 1), engine responds
trace_game("FAILURE 3: Kleis opens b3 (cell 1)", kleis_side=1, initial_bx=(1<<1), initial_bo=0)
