import os
import sys
import time
import random

# Color codes (pink/lavender scale)
PINKS = [
    "\033[38;2;255;240;245m",  # LavenderBlush (bright head)
    "\033[38;2;255;192;203m",  # Pink
    "\033[38;2;255;182;193m",  # LightPink
    "\033[38;2;243;198;241m",  # Pastel Pink
    "\033[38;2;216;191;216m",  # Thistle
    "\033[38;2;139;94;130m",   # Darker Purple/Pink (tail)
]
RESET = "\033[0m"

CUTE_JAP = ["🌸", "💮", "⛩️", "🍡", "🍥", "🍵", "🍣", "🍙", "🦊", "🐱", "🎏", "🎐", "🎋", "👘", "🗻", "🐾", "✨", "🐰", "🍀"]
CHARS = [chr(i) for i in range(0x30A0, 0x30FF)] + CUTE_JAP

try:
    cols, rows = os.get_terminal_size()
except:
    cols, rows = 80, 24

width = cols
height = rows - 1

heads = [-1] * width
lengths = [0] * width
delays = [0] * width
grid = [[" " for _ in range(width)] for _ in range(height)]
colors = [[RESET for _ in range(width)] for _ in range(height)]

# Ensure stdout handles UTF-8 (emojis) correctly on Windows
try:
    sys.stdout.reconfigure(encoding='utf-8')
except:
    pass

sys.stdout.write("\033[2J\033[H\033[?25l")
sys.stdout.flush()

try:
    while True:
        # Resize checking
        try:
            curr_cols, curr_rows = os.get_terminal_size()
            if curr_cols != width or curr_rows - 1 != height:
                width = curr_cols
                height = curr_rows - 1
                heads = [-1] * width
                lengths = [0] * width
                delays = [0] * width
                grid = [[" " for _ in range(width)] for _ in range(height)]
                colors = [[RESET for _ in range(width)] for _ in range(height)]
                sys.stdout.write("\033[2J\033[H")
                sys.stdout.flush()
        except:
            pass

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
                        grid[y][x] = random.choice(CHARS)
                        colors[y][x] = PINKS[0]
                        
                        # Apply gradient tail
                        for i in range(1, min(y + 1, lengths[x])):
                            color_idx = min(i, len(PINKS) - 1)
                            colors[y - i][x] = PINKS[color_idx]
                        
                        heads[x] += 1
                        delays[x] = random.randint(1, 2)
                    else:
                        # Fade out column
                        all_empty = True
                        for i in range(lengths[x]):
                            tail_y = height - 1 - i
                            if tail_y >= 0 and grid[tail_y][x] != " ":
                                all_empty = False
                                if random.random() < 0.25:
                                    grid[tail_y][x] = " "
                        
                        if all_empty:
                            heads[x] = -1

        # Draw frame
        sys.stdout.write("\033[H")
        out = []
        for y in range(height):
            line = []
            for x in range(width):
                line.append(colors[y][x] + grid[y][x])
            out.append("".join(line))
        sys.stdout.write("\n".join(out) + RESET)
        sys.stdout.flush()

        time.sleep(0.04)

except KeyboardInterrupt:
    pass
finally:
    sys.stdout.write("\033[?25h\033[2J\033[H")
    sys.stdout.flush()
