#!/usr/bin/env python3
"""
cbonsai.py - grow a random bonsai tree in your terminal.

A Python recreation of cbonsai (https://gitlab.com/jallbrit/cbonsai), a C/ncurses
program by John Allbritten. This port aims to match its CLI, growth algorithm,
and look as closely as practical using Python's `curses` module in place of
ncurses. It is a from-scratch reimplementation based on the project's public
documentation and behavior, not a line-for-line C->Python translation.

Usage:
    python3 cbonsai.py [OPTIONS]

Options (mirrors the real cbonsai):
    -l, --live              live mode: show each step of growth
    -t, --time=TIME         in live mode, wait TIME secs between steps [default: 0.03]
    -i, --infinite          infinite mode: keep growing trees
    -w, --wait=TIME         in infinite mode, wait TIME secs between trees [default: 4.00]
    -S, --screensaver       screensaver mode; equivalent to -li, quits on any keypress
    -m, --message=STR       attach message next to the tree
    -b, --base=INT          ascii-art plant base to use, 0 is none [default: 1]
    -c, --leaf=LIST         comma-delimited leaf strings, randomly chosen [default: &]
    -M, --multiplier=INT    branch multiplier; higher -> more branching [default: 5]
    -L, --life=INT          life; higher -> more growth [default: 32]
    -p, --print             print tree to terminal when finished (skip curses)
    -s, --seed=INT          seed random number generator
    -v, --verbose           print info about the generated tree after exit
    -h, --help              show this help and exit
"""

import argparse
import curses
import random
import shutil
import sys
import time

# ---------------------------------------------------------------------------
# Branch types

TRUNK = 0
SHOOT_LEFT = 1
SHOOT_RIGHT = 2
DYING = 3
DEAD = 4

# Color pair ids, matching cbonsai's default -k 2,3,10,11 (dark leaf, dark
# wood, light leaf, light wood) as closely as curses' 8/16-color palette allows.
PAIR_DARK_LEAF = 1
PAIR_DARK_WOOD = 2
PAIR_LIGHT_LEAF = 3
PAIR_LIGHT_WOOD = 4
PAIR_POT = 5
PAIR_MESSAGE = 6

# ASCII-art bases, echoing cbonsai's --base styles. {0} marks the horizontal
# center point where the trunk should start.
BASE_ART = {
    1: [
        r":___________./~~~\.___________:",
        r" \                             / ",
        r"  \_________________________ /",
        r"  (_)                     (_)",
    ],
    2: [
        r"( )___________________( )",
        r" (_)                 (_)",
    ],
}


class Counters:
    """Tracks stats about the generated tree, like the real cbonsai does."""

    def __init__(self):
        self.branches = 0
        self.shoots = 0
        self.shoot_counter = 0
        self.age = 0


class Bonsai:
    def __init__(self, width, height, life, multiplier, leaves, base, args):
        self.width = width
        self.height = height
        self.life = life
        self.multiplier = multiplier
        self.leaves = leaves
        self.base = base
        self.args = args
        self.counters = Counters()

        # Screen buffers: character + color-pair id per cell.
        self.buf = [[" "] * width for _ in range(height)]
        self.col = [[0] * width for _ in range(height)]

    # -- drawing -----------------------------------------------------------

    def set_cell(self, x, y, ch, pair):
        x, y = int(x), int(y)
        if 0 <= x < self.width and 0 <= y < self.height:
            self.buf[y][x] = ch
            self.col[y][x] = pair

    def draw_base(self):
        """Draw the ascii-art pot at the bottom of the screen."""
        art = BASE_ART.get(self.base)
        if not art:
            return 0
        start_y = self.height - len(art)
        for i, line in enumerate(art):
            start_x = max(0, (self.width - len(line)) // 2)
            for j, ch in enumerate(line):
                self.set_cell(start_x + j, start_y + i, ch, PAIR_POT)
        return len(art)

    def draw_message(self):
        msg = self.args.message
        if not msg:
            return
        box_width = min(len(msg) + 4, self.width - 2)
        text = msg[: box_width - 4]
        x0 = max(0, self.width - box_width - 2)
        y0 = max(0, self.height // 2 - 1)
        border_top = "-" * box_width
        for j, ch in enumerate(border_top):
            self.set_cell(x0 + j, y0, ch, PAIR_MESSAGE)
            self.set_cell(x0 + j, y0 + 2, ch, PAIR_MESSAGE)
        line = "| " + text.ljust(box_width - 4) + " |"
        for j, ch in enumerate(line):
            self.set_cell(x0 + j, y0 + 1, ch, PAIR_MESSAGE)

    # -- growth algorithm ----------------------------------------------------
    # Structurally mirrors cbonsai's approach: a recursive branch grower that
    # tracks branch `type`, remaining `life`, and `age`, chooses a delta each
    # step from a weighted table keyed on branch type/age, occasionally forks
    # off shoots, and terminates into leaf clusters as life runs out.

    def choose_delta(self, branch_type, life, age):
        if branch_type == TRUNK:
            if age <= 2 or life < 4:
                # young trunk: wobble around the base
                return random.choice([-1, 0, 1]), 0
            elif age < max(4, self.multiplier):
                # actively growing trunk: mostly upward, some lean
                dice = random.randint(0, 9)
                if dice <= 1:
                    return -2, -1
                elif dice == 2:
                    return -1, -1
                elif dice <= 5:
                    return 0, -1
                elif dice <= 7:
                    return 1, -1
                else:
                    return 2, -1
            else:
                # older trunk: arch over sideways more, climb less
                dice = random.randint(0, 9)
                if dice <= 1:
                    return -3, 0
                elif dice <= 3:
                    return -2, -1
                elif dice <= 5:
                    return 2, -1
                elif dice <= 7:
                    return 3, 0
                else:
                    return 0, -1
        elif branch_type == SHOOT_LEFT:
            dice = random.randint(0, 9)
            if dice <= 1:
                return -3, -2
            elif dice <= 3:
                return -3, -1
            elif dice <= 5:
                return -3, 0
            elif dice <= 8:
                return -2, -1
            else:
                return -1, -2
        elif branch_type == SHOOT_RIGHT:
            dice = random.randint(0, 9)
            if dice <= 1:
                return 3, -2
            elif dice <= 3:
                return 3, -1
            elif dice <= 5:
                return 3, 0
            elif dice <= 8:
                return 2, -1
            else:
                return 1, -2
        elif branch_type == DYING:
            table = [
                (0, -1), (0, -1), (1, -1), (-1, -1), (1, 0),
                (-1, 0), (1, 1), (-1, 1), (0, 1),
                (1, 0), (-1, 0), (1, -1), (-1, -1), (0, -1), (0, -1),
            ]
            return random.choice(table)
        return 0, 0

    def choose_char(self, branch_type, dx, dy):
        if branch_type in (TRUNK, SHOOT_LEFT, SHOOT_RIGHT):
            if dy == 0:
                return "/" if dx < 0 else "\\" if dx > 0 else "|"
            if dx == 0:
                return "|"
            if dx < 0:
                return "\\" if dy < 0 else "/"
            return "/" if dy < 0 else "\\"
        return "&"

    def choose_color(self, branch_type):
        if branch_type in (DYING, DEAD):
            return random.choice([PAIR_DARK_LEAF, PAIR_LIGHT_LEAF])
        return random.choice([PAIR_DARK_WOOD, PAIR_LIGHT_WOOD])

    def draw_leaf_cluster(self, x, y):
        for dxf in (-1, 0, 1):
            for dyf in (-1, 0, 1):
                if random.random() < 0.6:
                    ch = random.choice(self.leaves)
                    pair = random.choice([PAIR_DARK_LEAF, PAIR_LIGHT_LEAF])
                    self.set_cell(x + dxf, y + dyf, ch, pair)

    def grow_branch(self, x, y, branch_type, life, age, on_step=None):
        self.counters.branches += 1
        shoot_cooldown = self.multiplier

        while life > 0:
            life -= 1
            age = self.counters.age
            self.counters.age += 1

            dx, dy = self.choose_delta(branch_type, life, age)

            # A trunk nearing the end of its life dies into a canopy of shoots.
            # Also force it to die if it's about to run off the top of the
            # screen, so it always finishes as a leafy canopy instead of
            # scrolling off into nothing.
            if branch_type == TRUNK and (life < 3 or y <= 2):
                branch_type = DYING

            # Trunk periodically forks off left/right shoots as it climbs.
            if branch_type == TRUNK and life > 2:
                shoot_cooldown -= 1
                if shoot_cooldown <= 0 and life > self.multiplier // 2:
                    shoot_cooldown = self.multiplier + random.randint(-1, 1)
                    shoot_life = max(2, life - random.randint(1, 3))
                    self.counters.shoots += 1
                    if self.counters.shoots % 2 == 0:
                        self.grow_branch(x, y, SHOOT_LEFT, shoot_life, 0, on_step)
                    else:
                        self.grow_branch(x, y, SHOOT_RIGHT, shoot_life, 0, on_step)

            if branch_type in (SHOOT_LEFT, SHOOT_RIGHT) and (life == 0 or y <= 1):
                branch_type = DYING

            ch = self.choose_char(branch_type, dx, dy)
            pair = self.choose_color(branch_type)

            if branch_type == DYING:
                self.draw_leaf_cluster(x, y)
            else:
                self.set_cell(x, y, ch, pair)

            if on_step is not None:
                on_step()

            x += dx
            y += dy

            if y < 0 or y >= self.height or x < 0 or x >= self.width:
                break

        if branch_type == DYING:
            self.draw_leaf_cluster(x, y)


# ---------------------------------------------------------------------------
# Rendering helpers


def init_colors():
    curses.start_color()
    try:
        curses.use_default_colors()
        bg = -1
    except curses.error:
        bg = curses.COLOR_BLACK

    def pair(idx, fg, bright=False):
        try:
            curses.init_pair(idx, fg, bg)
        except curses.error:
            pass

    pair(PAIR_DARK_LEAF, curses.COLOR_GREEN)
    pair(PAIR_DARK_WOOD, curses.COLOR_YELLOW)
    pair(PAIR_LIGHT_LEAF, curses.COLOR_CYAN)
    pair(PAIR_LIGHT_WOOD, curses.COLOR_WHITE)
    pair(PAIR_POT, curses.COLOR_WHITE)
    pair(PAIR_MESSAGE, curses.COLOR_WHITE)


def render(stdscr, tree):
    for y in range(tree.height):
        for x in range(tree.width):
            ch = tree.buf[y][x]
            if ch == " ":
                continue
            pair = tree.col[y][x]
            attr = curses.color_pair(pair)
            if pair in (PAIR_LIGHT_LEAF, PAIR_LIGHT_WOOD):
                attr |= curses.A_BOLD
            try:
                stdscr.addstr(y, x, ch, attr)
            except curses.error:
                pass
    stdscr.refresh()


def print_plain(tree):
    """Fallback / --print renderer: dump the finished tree with ANSI colors."""
    ansi = {
        PAIR_DARK_LEAF: "\033[32m",
        PAIR_DARK_WOOD: "\033[33m",
        PAIR_LIGHT_LEAF: "\033[96m",
        PAIR_LIGHT_WOOD: "\033[97m",
        PAIR_POT: "\033[97m",
        PAIR_MESSAGE: "\033[97m",
        0: "\033[0m",
    }
    reset = "\033[0m"
    lines = []
    for y in range(tree.height):
        parts = []
        last_pair = None
        for x in range(tree.width):
            ch = tree.buf[y][x]
            pair = tree.col[y][x] if ch != " " else 0
            if pair != last_pair:
                parts.append(ansi.get(pair, reset))
                last_pair = pair
            parts.append(ch)
        lines.append("".join(parts) + reset)
    sys.stdout.write("\n".join(lines) + "\n")


# ---------------------------------------------------------------------------
# Main tree lifecycle


def grow_one_tree(stdscr, args, width, height):
    # Scale requested life to the available vertical space so tall --life
    # values on a small terminal still finish as a tree instead of scrolling
    # off the top (the top-of-screen safety valve in grow_branch also guards
    # against this, but this keeps proportions sane before that kicks in).
    effective_life = min(args.life, max(12, (height - 4) * 2))
    tree = Bonsai(width, height, effective_life, args.multiplier, args.leaf_list, args.base, args)
    pot_rows = tree.draw_base()
    trunk_x = width // 2
    trunk_y = height - pot_rows - 1

    def on_step():
        if args.live and stdscr is not None:
            stdscr.erase()
            tree.draw_base()
            tree.draw_message()
            render(stdscr, tree)
            time.sleep(args.time)

    tree.grow_branch(trunk_x, trunk_y, TRUNK, tree.life, 0, on_step if args.live else None)
    tree.draw_message()
    return tree


def run(stdscr, args):
    if stdscr is not None:
        curses.curs_set(0)
        init_colors()
        stdscr.erase()

    if args.seed is not None:
        random.seed(args.seed)

    if stdscr is not None:
        height, width = stdscr.getmaxyx()
        height = max(10, height - 1)
    else:
        cols, rows = shutil.get_terminal_size((80, 24))
        width, height = cols, max(10, rows - 2)

    if stdscr is not None:
        stdscr.nodelay(args.infinite or args.screensaver)

    while True:
        if args.seed is None:
            random.seed()
        tree = grow_one_tree(stdscr, args, width, height)

        if stdscr is not None:
            stdscr.erase()
            tree.draw_base()
            tree.draw_message()
            render(stdscr, tree)

        if args.print_tree or stdscr is None:
            print_plain(tree)

        if args.verbose:
            c = tree.counters
            sys.stderr.write(
                f"[cbonsai] branches: {c.branches}  shoots: {c.shoots}  "
                f"age steps: {c.age}\n"
            )

        if not (args.infinite or args.screensaver):
            break

        if stdscr is not None:
            stdscr.timeout(int(args.wait * 1000))
            key = stdscr.getch()
            if args.screensaver and key != -1:
                break
        else:
            time.sleep(args.wait)

    if stdscr is not None and not (args.infinite or args.screensaver):
        stdscr.nodelay(False)
        stdscr.getch()


def parse_args():
    p = argparse.ArgumentParser(
        prog="cbonsai",
        description="cbonsai is a beautifully random bonsai tree generator.",
        formatter_class=argparse.RawTextHelpFormatter,
    )
    p.add_argument("-l", "--live", action="store_true", help="live mode: show each step of growth")
    p.add_argument("-t", "--time", type=float, default=0.03, help="in live mode, wait TIME secs between steps of growth [default: 0.03]")
    p.add_argument("-i", "--infinite", action="store_true", help="infinite mode: keep growing trees")
    p.add_argument("-w", "--wait", type=float, default=4.00, help="in infinite mode, wait TIME secs between each tree [default: 4.00]")
    p.add_argument("-S", "--screensaver", action="store_true", help="screensaver mode; equivalent to -li, quits on any keypress")
    p.add_argument("-m", "--message", type=str, default=None, help="attach message next to the tree")
    p.add_argument("-b", "--base", type=int, default=1, choices=[0, 1, 2], help="ascii-art plant base to use, 0 is none [default: 1]")
    p.add_argument("-c", "--leaf", type=str, default="&", help="comma-delimited list of strings randomly chosen for leaves [default: &]")
    p.add_argument("-M", "--multiplier", type=int, default=5, help="branch multiplier; higher -> more branching (0-20) [default: 5]")
    p.add_argument("-L", "--life", type=int, default=32, help="life; higher -> more growth (0-200) [default: 32]")
    p.add_argument("-p", "--print", dest="print_tree", action="store_true", help="print tree to terminal when finished")
    p.add_argument("-s", "--seed", type=int, default=None, help="seed random number generator")
    p.add_argument("-v", "--verbose", action="store_true", help="print info about the generated tree after exit")

    args = p.parse_args()

    if args.screensaver:
        args.live = True
        args.infinite = True

    args.leaf_list = [s for s in args.leaf.split(",") if s] or ["&"]
    args.multiplier = max(0, min(20, args.multiplier))
    args.life = max(0, min(200, args.life))
    if args.time <= 0:
        args.time = 0.03

    return args


def main():
    args = parse_args()

    # -p prints a single finished tree without touching curses at all, same
    # as piping cbonsai's static mode straight to stdout.
    if args.print_tree and not (args.live or args.infinite or args.screensaver):
        run(None, args)
        return

    try:
        curses.wrapper(run, args)
    except curses.error as e:
        sys.stderr.write(f"cbonsai: terminal too small or unsupported ({e}); falling back to plain output\n")
        run(None, args)
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()