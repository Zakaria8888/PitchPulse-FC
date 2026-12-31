import argparse
import json
import math
import os
import subprocess
from pathlib import Path


def build_scenes(text: str, duration: int, scenes_json: str | None):
    if scenes_json and Path(scenes_json).exists():
        data = json.loads(Path(scenes_json).read_text(encoding="utf-8"))
        scenes = []
        for item in data:
            start = max(0.0, float(item.get("start", 0)))
            end = min(float(duration), float(item.get("end", duration)))
            if end > start:
                scenes.append({
                    "start": start,
                    "end": end,
                    "text": str(item.get("text", "")).strip(),
                })
        if scenes:
            return scenes

    parts = [p.strip() for p in text.replace("\r", "").split("\n") if p.strip()]
    if not parts:
        parts = [text.strip() or "PitchPulse-FC"]

    step = duration / len(parts)
    scenes = []
    for i, part in enumerate(parts):
        start = round(i * step, 2)
        end = round(min(float(duration), (i + 1) * step), 2)
        scenes.append({"start": start, "end": end, "text": part})
    return scenes


def escape_drawtext(s: str) -> str:
    return (
        s.replace("\\", "\\\\")
        .replace(":", "\\:")
        .replace("'", "\\'")
        .replace("[", "\\[")
        .replace("]", "\\]")
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--text", default="")
    parser.add_argument("--scenes-json", default="")
    parser.add_argument("--audio", default="")
    parser.add_argument("--font", default="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf")
    parser.add_argument("--duration", type=int, default=30)
    parser.add_argument("--out", default="out/reel_30s.mp4")
    args = parser.parse_args()

    duration = max(1, min(30, args.duration))
    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)

    scenes = build_scenes(args.text, duration, args.scenes_json or None)

    filters = [
        f"color=c=#0f172a:s=1080x1920:r=30:d={duration}[bg]",
        "[bg]drawbox=x=60:y=260:w=960:h=1400:color=#111827@0.85:t=fill[card]",
    ]
    current = "[card]"

    font_exists = Path(args.font).exists()
    for idx, sc in enumerate(scenes):
        safe_txt = escape_drawtext(sc["text"])
        next_label = f"[v{idx}]"
        if font_exists:
            draw = (
                f"{current}drawtext=fontfile='{escape_drawtext(args.font)}':"
                f"text='{safe_txt}':fontcolor=white:fontsize=54:"
                f"x=(w-text_w)/2:y=(h-text_h)/2:"
                f"enable='between(t,{sc['start']},{sc['end']})'{next_label}"
            )
        else:
            draw = (
                f"{current}drawtext=text='{safe_txt}':fontcolor=white:fontsize=54:"
                f"x=(w-text_w)/2:y=(h-text_h)/2:"
                f"enable='between(t,{sc['start']},{sc['end']})'{next_label}"
            )
        filters.append(draw)
        current = next_label

    cmd = ["ffmpeg", "-y"]
    has_audio = bool(args.audio and Path(args.audio).exists())
    if has_audio:
        cmd.extend(["-ss", "0", "-t", str(duration), "-i", args.audio])
    else:
        cmd.extend(["-f", "lavfi", "-t", str(duration), "-i", "anullsrc=r=44100:cl=stereo"])

    cmd.extend([
        "-filter_complex",
        ";".join(filters),
        "-map",
        current,
        "-map",
        "0:a?",
        "-c:v",
        "libx264",
        "-preset",
        "veryfast",
        "-crf",
        "23",
        "-pix_fmt",
        "yuv420p",
        "-c:a",
        "aac",
        "-b:a",
        "128k",
        "-shortest",
        str(out_path),
    ])

    subprocess.run(cmd, check=True)
    print(f"Rendered: {out_path}")


if __name__ == "__main__":
    main()
