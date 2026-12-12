"""Perfect minimax TTT engine with TEI-like protocol (stdin/stdout)."""
import sys

WIN_PATTERNS = [[0,1,2], [3,4,5], [6,7,8], [0,3,6], [1,4,7], [2,5,8], [0,4,8], [2,4,6]]
SQUARES = ["a3", "b3", "c3", "a2", "b2", "c2", "a1", "b1", "c1"]


def check_winner(board):
    for p in WIN_PATTERNS:
        if board[p[0]] == board[p[1]] == board[p[2]] != 0:
            return board[p[0]]
    return 0


def minimax(board, is_maximizing):
    w = check_winner(board)
    if w != 0:
        return w * 10
    if 0 not in board:
        return 0
    if is_maximizing:
        best = -100
        for i in range(9):
            if board[i] == 0:
                board[i] = 1
                best = max(best, minimax(board, False))
                board[i] = 0
        return best
    else:
        best = 100
        for i in range(9):
            if board[i] == 0:
                board[i] = -1
                best = min(best, minimax(board, True))
                board[i] = 0
        return best


def get_best_move(board, side):
    """side: 1 = maximizing (X), -1 = minimizing (O)"""
    best_val = -100 if side == 1 else 100
    best_move = None
    for i in range(9):
        if board[i] == 0:
            board[i] = side
            val = minimax(board, side != 1)
            board[i] = 0
            if side == 1 and val > best_val:
                best_val = val
                best_move = i
            elif side == -1 and val < best_val:
                best_val = val
                best_move = i
    return best_move


def main():
    board = [0] * 9
    engine_side = 1  # engine plays X by default

    for line in sys.stdin:
        tokens = line.strip().split()
        if not tokens:
            continue
        cmd = tokens[0]

        if cmd in ("tei", "uci"):
            print("id name PerfectTTT")
            print("id author Minimax")
            print("teiok")
        elif cmd == "isready":
            print("readyok")
        elif cmd == "teinewgame":
            board = [0] * 9
        elif cmd == "setoption":
            if "side" in tokens:
                idx = tokens.index("side") + 1
                if idx < len(tokens):
                    engine_side = 1 if tokens[idx] == "x" else -1
        elif cmd == "position":
            board = [0] * 9
            if len(tokens) > 2 and tokens[1] == "moves":
                turn = 1  # X always goes first
                for m in tokens[2:]:
                    if m in SQUARES:
                        idx = SQUARES.index(m)
                        board[idx] = turn
                        turn = -turn
        elif cmd == "go":
            move_idx = get_best_move(board, engine_side)
            if move_idx is not None:
                print(f"bestmove {SQUARES[move_idx]}")
            else:
                print("bestmove resign")
        elif cmd == "quit":
            break
        sys.stdout.flush()


if __name__ == "__main__":
    main()
