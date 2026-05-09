#!/usr/bin/env python3
import json
import os
import sys

CACHE_FILE = os.path.expanduser("~/.claude/statusline-cache.json")
GRAD = "⣀⣄⣤⣦⣶⣷⣿"
LCAP = ""
RCAP = ""

FG = (26, 27, 38)
MODEL_BG = (247, 118, 142)
COST_BG = (224, 175, 104)
CTX_BG = (67, 255, 175)
FIVE_BG = (122, 162, 247)
SEVEN_BG = (187, 154, 247)

WARN_FG = (125, 26, 46)


def fg(rgb):
    return f"\033[38;2;{rgb[0]};{rgb[1]};{rgb[2]}m"


def bg(rgb):
    return f"\033[48;2;{rgb[0]};{rgb[1]};{rgb[2]}m"


def reset():
    return "\033[0m"


def bold():
    return "\033[1m"


def gradient_bar(pct, width):
    if pct is None:
        return " " * width
    p = max(0.0, min(100.0, float(pct))) / 100.0
    total = p * width
    out = []
    levels = len(GRAD) - 1
    for i in range(width):
        cell = total - i
        if cell >= 1:
            out.append(GRAD[-1])
        elif cell <= 0:
            out.append(" ")
        else:
            idx = round(cell * levels)
            idx = max(0, min(levels, idx))
            out.append(GRAD[idx])
    return "".join(out)


def pill(text, bg_rgb, fg_rgb=FG, bold_text=True):
    parts = []
    parts.append(fg(bg_rgb))
    parts.append(LCAP)
    parts.append(reset())
    parts.append(bg(bg_rgb))
    parts.append(fg(fg_rgb))
    if bold_text:
        parts.append(bold())
    parts.append(text)
    parts.append(reset())
    parts.append(fg(bg_rgb))
    parts.append(RCAP)
    parts.append(reset())
    return "".join(parts)


def num(v):
    if v is None:
        return None
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def load_cache():
    try:
        with open(CACHE_FILE) as f:
            return json.load(f)
    except Exception:
        return {}


def save_cache(d):
    try:
        with open(CACHE_FILE, "w") as f:
            json.dump(d, f)
    except Exception:
        pass


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        data = {}

    cache = load_cache()

    model = (data.get("model") or {}).get("display_name") or cache.get("model") or "Claude"
    cost = num(((data.get("cost") or {}).get("total_cost_usd")))
    if cost is None:
        cost = num(cache.get("cost"))
    ctx_pct = num(((data.get("context_window") or {}).get("used_percentage")))
    if ctx_pct is None:
        ctx_pct = num(cache.get("ctx"))
    rl = data.get("rate_limits") or {}
    five_pct = num(((rl.get("five_hour") or {}).get("used_percentage")))
    if five_pct is None:
        five_pct = num(cache.get("five"))
    seven_pct = num(((rl.get("seven_day") or {}).get("used_percentage")))
    if seven_pct is None:
        seven_pct = num(cache.get("seven"))

    save_cache({
        "model": model,
        "cost": cost,
        "ctx": ctx_pct,
        "five": five_pct,
        "seven": seven_pct,
    })

    bar_w = 7

    segments = []
    segments.append(pill(f" {model} ", MODEL_BG))

    if cost is not None:
        cost_fg = WARN_FG if cost >= 5.0 else FG
        segments.append(pill(f" ${cost:.2f} ", COST_BG, cost_fg))

    ctx_bar = gradient_bar(ctx_pct, bar_w)
    ctx_label = f"{int(round(ctx_pct))}%" if ctx_pct is not None else "--"
    ctx_fg = WARN_FG if (ctx_pct is not None and ctx_pct >= 80) else FG
    segments.append(pill(f" ctx {ctx_bar} {ctx_label} ", CTX_BG, ctx_fg))

    if five_pct is not None:
        five_bar = gradient_bar(five_pct, bar_w)
        five_label = f"{int(round(five_pct))}%"
        five_fg = WARN_FG if five_pct >= 80 else FG
        segments.append(pill(f" 5h {five_bar} {five_label} ", FIVE_BG, five_fg))

    if seven_pct is not None:
        seven_label = f"{int(round(seven_pct))}%"
        segments.append(pill(f" 7d {seven_label} ", SEVEN_BG, FG))

    sys.stdout.write(" ".join(segments))


if __name__ == "__main__":
    main()
