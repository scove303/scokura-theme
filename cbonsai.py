import os
import sys
import time
import random

# Color codes
BROWN = "\033[38;2;139;94;60m"
PINK_L = "\033[38;2;255;182;193m"
PINK_D = "\033[38;2;243;198;241m"
GREEN = "\033[38;2;181;234;215m"
RESET = "\033[0m"

# Get terminal size
try:
    cols, rows = os.get_terminal_size()
except:
    cols, rows = 80, 24

width = cols
height = rows - 2

# Screen buffer
buf = [[" " for _ in range(width)] for _ in range(height)]
colors = [[RESET for _ in range(width)] for _ in range(height)]

def set_char(x, y, char, color):
    if 0 <= x < width and 0 <= y < height:
        buf[y][x] = char
        colors[y][x] = color

def draw():
    # Cursor to top-left
    sys.stdout.write("\033[H")
    out = []
    for y in range(height):
        line = []
        for x in range(width):
            line.append(colors[y][x] + buf[y][x])
        out.append("".join(line))
    sys.stdout.write("\n".join(out) + RESET)
    sys.stdout.flush()

def grow_branch(x, y, dx, dy, length, thickness):
    if length <= 0 or thickness <= 0:
        # Draw leaves/cherry blossoms at the tips
        for dx_f in [-1, 0, 1]:
            for dy_f in [-1, 0, 1]:
                if random.random() < 0.7:
                    char = random.choice(["🌸", "✿", "*", "o"])
                    color = random.choice([PINK_L, PINK_D])
                    set_char(int(x) + dx_f, int(y) + dy_f, char, color)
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

    set_char(int(x), int(y), char, BROWN)
    
    # Render grow live!
    draw()
    time.sleep(0.015)

    # Grow next step
    nx = x + dx
    ny = y + dy

    # Slightly perturb direction
    ndx = dx + random.uniform(-0.3, 0.3)
    ndy = dy + random.uniform(-0.1, 0.1)
    # Clamp dy to be always upward/horizontal
    if ndy > -0.1:
        ndy = -0.2

    # Normalize vectors slightly
    mag = (ndx**2 + ndy**2)**0.5
    if mag > 0:
        ndx = (ndx / mag) * 1.0
        ndy = (ndy / mag) * 0.8

    # Branching probability
    if length > 3 and random.random() < 0.25:
        # Spawn two child branches
        grow_branch(nx, ny, ndx - 0.4, ndy, length - 1, thickness - 1)
        grow_branch(nx, ny, ndx + 0.4, ndy, length - 1, thickness - 1)
    else:
        grow_branch(nx, ny, ndx, ndy, length - 1, thickness)

if __name__ == "__main__":
    # Ensure stdout handles UTF-8 (emojis) correctly on Windows
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except:
        pass
    # Clear screen
    sys.stdout.write("\033[2J\033[H\033[?25l")
    sys.stdout.flush()
    try:
        # Grow starting from bottom center
        grow_branch(width // 2, height - 1, 0.0, -0.9, 15, 4)
        draw()
    finally:
        sys.stdout.write("\033[?25h")
        sys.stdout.flush()
    # Keep output visible
    try:
        input("\nPress Enter to exit...")
    except KeyboardInterrupt:
        pass
