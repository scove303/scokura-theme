import os
import sys
import time
import random
import argparse

# Colors
BROWN = "\033[38;2;139;94;60m"
PINK_L = "\033[38;2;255;182;193m"
PINK_D = "\033[38;2;243;198;241m"
RESET = "\033[0m"

BASE_ART = {
    1: [
        r":___________./~~~\.___________:",
        r" \                             / ",
        r"  \___________________________/  ",
        r"  (_)                       (_)  "
    ],
    2: [
        r"( )___________________( )",
        r" (_)                 (_)"
    ]
}

# Branch types
TRUNK = 0
SHOOT_LEFT = 1
SHOOT_RIGHT = 2
DYING = 3

class Bonsai:
    def __init__(self, args, width, height):
        self.args = args
        self.width = width
        self.height = height
        
        self.buf = [[" " for _ in range(width)] for _ in range(height)]
        self.colors = [[RESET for _ in range(width)] for _ in range(height)]
        
        self.leaves = args.leaf.split(",") if args.leaf else ["🌸", "✿", "*", "o"]
        self.leaf_colors = [PINK_L, PINK_D]

    def set_cell(self, x, y, char, color):
        x, y = int(x), int(y)
        if 0 <= x < self.width and 0 <= y < self.height:
            self.buf[y][x] = char
            self.colors[y][x] = color
            if self.args.live:
                sys.stdout.write(f"\033[{y+1};{x+1}H{color}{char}")
                sys.stdout.flush()
                time.sleep(self.args.time)

    def draw_base(self):
        art = BASE_ART.get(self.args.base)
        if not art:
            return 0
        
        start_y = self.height - len(art)
        for i, line in enumerate(art):
            start_x = max(0, (self.width - len(line)) // 2)
            for j, ch in enumerate(line):
                self.set_cell(start_x + j, start_y + i, ch, RESET)
        return len(art)

    def draw_message(self):
        msg = self.args.message
        if not msg:
            return
        box_width = min(len(msg) + 4, self.width - 2)
        text = msg[:box_width - 4]
        x0 = max(0, self.width - box_width - 4)
        y0 = max(0, self.height // 2 - 1)
        
        for j, ch in enumerate("-" * box_width):
            self.set_cell(x0 + j, y0, ch, RESET)
            self.set_cell(x0 + j, y0 + 2, ch, RESET)
        
        line = "| " + text.ljust(box_width - 4) + " |"
        for j, ch in enumerate(line):
            self.set_cell(x0 + j, y0 + 1, ch, RESET)

    def choose_delta(self, branch_type, life, age):
        if branch_type == TRUNK:
            if age <= 2 or life < 4:
                return random.choice([-1, 0, 1]), 0
            elif age < max(4, self.args.multiplier):
                dice = random.randint(0, 9)
                if dice <= 1: return -2, -1
                elif dice == 2: return -1, -1
                elif dice <= 5: return 0, -1
                elif dice <= 7: return 1, -1
                else: return 2, -1
            else:
                dice = random.randint(0, 9)
                if dice <= 1: return -3, 0
                elif dice <= 3: return -2, -1
                elif dice <= 5: return 2, -1
                elif dice <= 7: return 3, 0
                else: return 0, -1
        elif branch_type == SHOOT_LEFT:
            dice = random.randint(0, 9)
            if dice <= 1: return -3, -2
            elif dice <= 3: return -3, -1
            elif dice <= 5: return -3, 0
            elif dice <= 8: return -2, -1
            else: return -1, -2
        elif branch_type == SHOOT_RIGHT:
            dice = random.randint(0, 9)
            if dice <= 1: return 3, -2
            elif dice <= 3: return 3, -1
            elif dice <= 5: return 3, 0
            elif dice <= 8: return 2, -1
            else: return 1, -2
        elif branch_type == DYING:
            table = [
                (0, -1), (0, -1), (1, -1), (-1, -1), (1, 0),
                (-1, 0), (1, 1), (-1, 1), (0, 1)
            ]
            return random.choice(table)
        return 0, 0

    def choose_char(self, branch_type, dx, dy):
        if branch_type in (TRUNK, SHOOT_LEFT, SHOOT_RIGHT):
            if dy == 0:
                return "/" if dx < 0 else "\\" if dx > 0 else "~"
            if dx == 0:
                return "|"
            if dx < 0:
                return "\\" if dy < 0 else "/"
            return "/" if dy < 0 else "\\"
        return random.choice(self.leaves)

    def draw_leaf_cluster(self, x, y):
        for dxf in (-1, 0, 1):
            for dyf in (-1, 0, 1):
                if random.random() < 0.6:
                    ch = random.choice(self.leaves)
                    color = random.choice(self.leaf_colors)
                    self.set_cell(x + dxf, y + dyf, ch, color)

    def grow_branch(self, x, y, branch_type, life, age):
        shoot_cooldown = self.args.multiplier
        while life > 0:
            life -= 1
            age += 1
            dx, dy = self.choose_delta(branch_type, life, age)

            if branch_type == TRUNK and (life < 3 or y <= 3):
                branch_type = DYING

            if branch_type in (TRUNK, SHOOT_LEFT, SHOOT_RIGHT) and life > 2:
                shoot_cooldown -= 1
                if shoot_cooldown <= 0:
                    shoot_life = max(2, life - random.randint(1, 3))
                    shoot_cooldown = self.args.multiplier + random.randint(-1, 1)
                    
                    if branch_type == TRUNK:
                        next_type = SHOOT_LEFT if random.random() < 0.5 else SHOOT_RIGHT
                    elif branch_type == SHOOT_LEFT:
                        next_type = SHOOT_LEFT if random.random() < 0.7 else DYING
                    else:
                        next_type = SHOOT_RIGHT if random.random() < 0.7 else DYING
                        
                    self.grow_branch(x, y, next_type, shoot_life, 0)

            if branch_type in (SHOOT_LEFT, SHOOT_RIGHT) and (life == 0 or y <= 2):
                branch_type = DYING

            ch = self.choose_char(branch_type, dx, dy)
            color = self.leaf_colors[0] if branch_type == DYING else BROWN
            
            if branch_type == DYING:
                self.draw_leaf_cluster(x, y)
            else:
                self.set_cell(x, y, ch, color)

            x += dx
            y += dy

            if y < 0 or y >= self.height or x < 0 or x >= self.width:
                break
        
        if branch_type == DYING:
            self.draw_leaf_cluster(x, y)

    def draw_buffer(self):
        sys.stdout.write("\033[H")
        out = []
        for y in range(self.height):
            line = []
            for x in range(self.width):
                line.append(self.colors[y][x] + self.buf[y][x])
            out.append("".join(line))
        sys.stdout.write("\n".join(out) + RESET)
        sys.stdout.flush()

def check_key():
    if os.name == 'nt':
        import msvcrt
        if msvcrt.kbhit():
            msvcrt.getch()
            return True
    else:
        import select
        r, _, _ = select.select([sys.stdin], [], [], 0)
        if r:
            sys.stdin.read(1)
            return True
    return False

def bloom_step(bonsai, height, pot_rows, width):
    branches = []
    for y in range(height):
        for x in range(width):
            if bonsai.buf[y][x] in ["|", "/", "\\", "~"]:
                branches.append((x, y))
    
    if branches:
        bx, by = random.choice(branches)
        if by < height - pot_rows - 2:
            dx = random.choice([-2, -1, 1, 2])
            dy = random.choice([-1, 0, 0, 1])
            if random.random() < 0.75:
                bonsai.draw_leaf_cluster(bx + dx, by + dy)
            else:
                bonsai.grow_branch(bx + dx, by + dy, DYING, random.randint(1, 2), 10)
    time.sleep(0.15)

def run_lifecycle(args):
    try:
        cols, rows = os.get_terminal_size()
    except:
        cols, rows = 80, 24
    
    width = cols
    height = rows - 2
    
    # Hide cursor
    sys.stdout.write("\033[2J\033[H\033[?25l")
    sys.stdout.flush()

    try:
        while True:
            if args.seed is not None:
                random.seed(args.seed)
            else:
                random.seed()
                
            try:
                curr_cols, curr_rows = os.get_terminal_size()
                if curr_cols != width or curr_rows - 2 != height:
                    width = curr_cols
                    height = curr_rows - 2
                    sys.stdout.write("\033[2J\033[H")
                    sys.stdout.flush()
            except:
                pass

            bonsai = Bonsai(args, width, height)
            pot_rows = bonsai.draw_base()
            bonsai.draw_message()
            
            # Start trunk growth
            trunk_x = width // 2
            trunk_y = height - pot_rows - 1
            bonsai.grow_branch(trunk_x, trunk_y, TRUNK, args.life, 0)
            
            bonsai.draw_message()
            bonsai.draw_buffer()
            
            if not (args.infinite or args.screensaver):
                # Standard mode: keep blooming side foliage until keypress
                sys.stdout.write(f"\033[{height+1};1H{RESET}🌸 Press any key to exit... ")
                sys.stdout.flush()
                while not check_key():
                    bloom_step(bonsai, height, pot_rows, width)
                break
            else:
                # Screensaver/Infinite mode: bloom for the wait time
                start_wait = time.time()
                while (time.time() - start_wait) < args.wait:
                    if check_key():
                        return
                    bloom_step(bonsai, height, pot_rows, width)
                
                sys.stdout.write("\033[2J\033[H")
                sys.stdout.flush()
    except KeyboardInterrupt:
        pass
    finally:
        sys.stdout.write("\033[?25h\033[2J\033[H")
        sys.stdout.flush()

if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except:
        pass

    parser = argparse.ArgumentParser(description="cbonsai - Grow animated Sakura trees in terminal.")
    parser.add_argument("-l", "--live", action="store_true", default=True, help="live mode: show each step of growth")
    parser.add_argument("-t", "--time", type=float, default=0.015, help="wait TIME between steps of growth [default: 0.015]")
    parser.add_argument("-i", "--infinite", action="store_true", help="infinite mode: keep growing trees")
    parser.add_argument("-w", "--wait", type=float, default=4.00, help="wait TIME between trees in infinite mode [default: 4.00]")
    parser.add_argument("-S", "--screensaver", action="store_true", help="screensaver mode")
    parser.add_argument("-m", "--message", type=str, default=None, help="attach message next to tree")
    parser.add_argument("-b", "--base", type=int, default=1, choices=[0, 1, 2], help="pot base to use [default: 1]")
    parser.add_argument("-c", "--leaf", type=str, default=None, help="comma-delimited leaves [default: 🌸,✿,*,o]")
    parser.add_argument("-M", "--multiplier", type=int, default=5, help="multiplier [default: 5]")
    parser.add_argument("-L", "--life", type=int, default=32, help="life [default: 32]")
    parser.add_argument("-p", "--print", action="store_true", help="print tree static")
    parser.add_argument("-s", "--seed", type=int, default=None, help="seed random generator")
    parser.add_argument("-v", "--verbose", action="store_true", help="verbose output")

    args = parser.parse_args()
    
    if args.screensaver:
        args.live = True
        args.infinite = True
        
    run_lifecycle(args)