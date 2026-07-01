import os
import sys
import time
import random

# Color codes
BROWN = "\033[38;2;139;94;60m"
PINK_L = "\033[38;2;255;182;193m"
PINK_D = "\033[38;2;243;198;241m"
RESET = "\033[0m"

PINKS = [
    "\033[38;2;255;240;245m",  # Bright head
    "\033[38;2;255;192;203m",
    "\033[38;2;255;182;193m",
    "\033[38;2;243;198;241m",
    "\033[38;2;216;191;216m",
    "\033[38;2;139;94;130m",   # Dark tail
]

CUTE_JAP = ["🌸", "💮", "⛩️", "🍡", "🍥", "🍵", "🍣", "🍙", "🦊", "🐱", "🎏", "🎐", "🎋", "👘", "🗻", "🐾", "✨", "🐰", "🍀"]
CHARS = [chr(i) for i in range(0x30A0, 0x30FF)] + CUTE_JAP

try:
    cols, rows = os.get_terminal_size()
except:
    cols, rows = 80, 24

width = cols
height = rows - 2

# Buffers
matrix_grid = [[" " for _ in range(width)] for _ in range(height)]
matrix_colors = [[RESET for _ in range(width)] for _ in range(height)]

bonsai_grid = [[" " for _ in range(width)] for _ in range(height)]
bonsai_colors = [[RESET for _ in range(width)] for _ in range(height)]

# Matrix state
heads = [-1] * width
lengths = [0] * width
delays = [0] * width

# Bonsai growth state (stack for recursive simulation)
bonsai_stack = []
active_bonsai = True

def init_bonsai():
    bonsai_stack.append((width // 2, height - 1, 0.0, -0.9, 15, 4))

def update_matrix():
    for x in range(width):
        if heads[x] == -1:
            if random.random() < 0.015:
                heads[x] = 0
                lengths[x] = random.randint(8, height - 3)
                delays[x] = random.randint(1, 3)
        else:
            delays[x] -= 1
            if delays[x] <= 0:
                y = heads[x]
                if y < height:
                    matrix_grid[y][x] = random.choice(CHARS)
                    matrix_colors[y][x] = PINKS[0]
                    for i in range(1, min(y + 1, lengths[x])):
                        color_idx = min(i, len(PINKS) - 1)
                        matrix_colors[y - i][x] = PINKS[color_idx]
                    heads[x] += 1
                    delays[x] = random.randint(1, 2)
                else:
                    all_empty = True
                    for i in range(lengths[x]):
                        tail_y = height - 1 - i
                        if tail_y >= 0 and matrix_grid[tail_y][x] != " ":
                            all_empty = False
                            if random.random() < 0.25:
                                matrix_grid[tail_y][x] = " "
                    if all_empty:
                        heads[x] = -1

def update_bonsai():
    global active_bonsai
    if not bonsai_stack:
        active_bonsai = False
        return

    x, y, dx, dy, length, thickness = bonsai_stack.pop()

    if length <= 0 or thickness <= 0:
        # Draw leaves at tips
        for dx_f in [-1, 0, 1]:
            for dy_f in [-1, 0, 1]:
                if random.random() < 0.7:
                    nx, ny = int(x) + dx_f, int(y) + dy_f
                    if 0 <= nx < width and 0 <= ny < height:
                        bonsai_grid[ny][nx] = random.choice(["🌸", "✿", "*", "o"])
                        bonsai_colors[ny][nx] = random.choice([PINK_L, PINK_D])
        return

    # Draw current branch segment
    char = "|"
    if abs(dx) > 1.5 * abs(dy):
        char = "_"
    elif dx > 0.5 and dy < -0.5:
        char = "/"
    elif dx < -0.5 and dy < -0.5:
        char = "\\"
    elif dy < -0.5:
        char = "|"

    nx, ny = int(x), int(y)
    if 0 <= nx < width and 0 <= ny < height:
        bonsai_grid[ny][nx] = char
        bonsai_colors[ny][nx] = BROWN

    # Grow next step
    next_x = x + dx
    next_y = y + dy

    ndx = dx + random.uniform(-0.3, 0.3)
    ndy = dy + random.uniform(-0.1, 0.1)
    if ndy > -0.1:
        ndy = -0.2

    mag = (ndx**2 + ndy**2)**0.5
    if mag > 0:
        ndx = (ndx / mag) * 1.0
        ndy = (ndy / mag) * 0.8

    # Branching probability
    if length > 3 and random.random() < 0.25:
        bonsai_stack.append((next_x, next_y, ndx - 0.4, ndy, length - 1, thickness - 1))
        bonsai_stack.append((next_x, next_y, ndx + 0.4, ndy, length - 1, thickness - 1))
    else:
        bonsai_stack.append((next_x, next_y, ndx, ndy, length - 1, thickness))

def draw_combined():
    sys.stdout.write("\033[H")
    out = []
    for y in range(height):
        line = []
        for x in range(width):
            if bonsai_grid[y][x] != " ":
                line.append(bonsai_colors[y][x] + bonsai_grid[y][x])
            else:
                line.append(matrix_colors[y][x] + matrix_grid[y][x])
        out.append("".join(line))
    sys.stdout.write("\n".join(out) + RESET)
    sys.stdout.flush()

if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except:
        pass

    sys.stdout.write("\033[2J\033[H\033[?25l")
    sys.stdout.flush()

    init_bonsai()

    try:
        while True:
            try:
                curr_cols, curr_rows = os.get_terminal_size()
                if curr_cols != width or curr_rows - 2 != height:
                    width = curr_cols
                    height = curr_rows - 2
                    matrix_grid = [[" " for _ in range(width)] for _ in range(height)]
                    matrix_colors = [[RESET for _ in range(width)] for _ in range(height)]
                    bonsai_grid = [[" " for _ in range(width)] for _ in range(height)]
                    bonsai_colors = [[RESET for _ in range(width)] for _ in range(height)]
                    heads = [-1] * width
                    lengths = [0] * width
                    delays = [0] * width
                    bonsai_stack = []
                    init_bonsai()
                    sys.stdout.write("\033[2J\033[H")
                    sys.stdout.flush()
            except:
                pass

            update_matrix()
            if active_bonsai:
                for _ in range(2):
                    update_bonsai()
            
            draw_combined()
            time.sleep(0.04)
    except KeyboardInterrupt:
        pass
    finally:
        sys.stdout.write("\033[?25h\033[2J\033[H")
        sys.stdout.flush()
