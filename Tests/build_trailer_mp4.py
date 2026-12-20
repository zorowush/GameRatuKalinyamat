#!/usr/bin/env python3
"""
Builds the final 1280x720 30 FPS H.264/AAC demonstration trailer MP4 from
Godot Movie Maker output (builds/video/tmp/raw_trailer.avi) and mixes
crossfaded BGM tracks from Assets/Audio/BGM/.

Also verifies stream specs + audio volume and extracts 11 verification
keyframes into the conversation artifact directory for visual inspection.
"""

from pathlib import Path
import re
import subprocess
import sys

import imageio_ffmpeg

ROOT = Path(__file__).resolve().parent.parent
RAW_AVI = ROOT / "builds" / "video" / "tmp" / "raw_trailer.avi"
OUT_MP4 = ROOT / "builds" / "video" / "JejakSangRatu_Trailer_Demo.mp4"
BGM_DIR = ROOT / "Assets" / "Audio" / "BGM"
ARTIFACT_DIR = Path(
    r"C:\Users\recovery\.gemini\antigravity\brain\02e2652b-6f8a-4f9b-a8ea-b588862ef4dd"
)

KEYFRAME_TIMESTAMPS = [
    2.0,   # Intro Title Card
    9.0,   # MainMenu + SettingsDrawer open
    14.0,  # Opening Cutscene
    21.8,  # Level 1 Keraton Y-Sort / Pendopo fade 0.48
    27.5,  # Level 1 Manuskrip Lontar Dialogue
    33.0,  # Level 1 ChronologyPuzzle green solved feedback
    39.0,  # Level 2 Harbor + Minimap [M]
    44.5,  # Level 2 Commenda Trade + NusantaraMapWidget
    50.5,  # Level 2 SpiceCatchGame live arcade
    57.2,  # Level 3 Armada Malaka
    61.4,  # Level 3A Expedition Strategy
    65.7,  # Level 3B Heritage Quiz
    68.5,  # EndingScreen (315 Poin + 3 Lencana)
    73.5,  # Outro Credits Card
]


def run_ffmpeg(ffmpeg_exe: str, args: list[str], capture: bool = False) -> subprocess.CompletedProcess:
    cmd = [ffmpeg_exe, *args]
    return subprocess.run(
        cmd,
        cwd=str(ROOT),
        check=True,
        capture_output=capture,
        text=True,
        encoding="utf-8",
        errors="replace",
    )


def main() -> int:
    if not RAW_AVI.exists():
        print(f"ERROR: Raw movie not found: {RAW_AVI}", file=sys.stderr)
        return 1

    def resolve_bgm(stem: str) -> Path:
        ogg = BGM_DIR / f"{stem}.ogg"
        mp3 = BGM_DIR / f"{stem}.mp3"
        return ogg if ogg.exists() else mp3

    bgm_menu = resolve_bgm("bgm_menu")
    bgm_lv1 = resolve_bgm("bgm_level1")
    bgm_lv2 = resolve_bgm("bgm_level2")
    bgm_lv3 = resolve_bgm("bgm_level3")
    bgm_end = resolve_bgm("bgm_ending")
    for p in (bgm_menu, bgm_lv1, bgm_lv2, bgm_lv3, bgm_end):
        if not p.exists():
            print(f"ERROR: Missing BGM track: {p}", file=sys.stderr)
            return 1

    OUT_MP4.parent.mkdir(parents=True, exist_ok=True)
    ARTIFACT_DIR.mkdir(parents=True, exist_ok=True)
    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    print(f"Using FFmpeg: {ffmpeg_exe}")

    # 1. Inspect raw AVI before encoding
    probe_raw = subprocess.run(
        [ffmpeg_exe, "-hide_banner", "-i", str(RAW_AVI)],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    print("--- RAW AVI INFO ---")
    for line in probe_raw.stderr.splitlines():
        if "Duration:" in line or "Stream #" in line:
            print(line.strip())

    # 2. Mix 5 crossfaded v11 BGM tracks & transcode video to Full HD 1920x1080 30 FPS H.264/AAC MP4 + subtle watermark
    wm_filter = (
        "drawtext=fontfile='Assets/Fonts/PlusJakartaSans.ttf':"
        "text='© 2026 Jejak Sang Ratu • zorowush.github.io/GameRatuKalinyamat':"
        "fontsize=20:fontcolor=#F5EAD0@0.65:shadowcolor=black@0.72:shadowx=2:shadowy=2:"
        "x=w-tw-26:y=h-th-20"
    )
    filter_complex = (
        f"[0:v]scale=1920:1080:flags=lanczos,fps=30,{wm_filter},format=yuv420p[vout];"
        "[1:a]atrim=0:18.7,asetpts=PTS-STARTPTS,"
        "aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo,"
        "afade=t=in:st=0:d=1.2[a1];"
        "[2:a]atrim=0:18.2,asetpts=PTS-STARTPTS,"
        "aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[a2];"
        "[3:a]atrim=0:21.0,asetpts=PTS-STARTPTS,"
        "aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[a3];"
        "[4:a]atrim=0:13.5,asetpts=PTS-STARTPTS,"
        "aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[a4];"
        "[5:a]atrim=0:12.0,asetpts=PTS-STARTPTS,"
        "aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[a5];"
        "[a1][a2]acrossfade=d=1.2:c1=tri:c2=tri[a12];"
        "[a12][a3]acrossfade=d=1.2:c1=tri:c2=tri[a123];"
        "[a123][a4]acrossfade=d=1.2:c1=tri:c2=tri[a1234];"
        "[a1234][a5]acrossfade=d=1.2:c1=tri:c2=tri,"
        "atrim=0:76.0,asetpts=PTS-STARTPTS,"
        "afade=t=out:st=73.2:d=2.8,volume=0.88[aout]"
    )

    encode_args = [
        "-y",
        "-hide_banner",
        "-loglevel", "warning",
        "-i", str(RAW_AVI),
        "-stream_loop", "-1", "-i", str(bgm_menu),
        "-stream_loop", "-1", "-i", str(bgm_lv1),
        "-stream_loop", "-1", "-i", str(bgm_lv2),
        "-stream_loop", "-1", "-i", str(bgm_lv3),
        "-stream_loop", "-1", "-i", str(bgm_end),
        "-filter_complex", filter_complex,
        "-map", "[vout]",
        "-map", "[aout]",
        "-c:v", "libx264",
        "-preset", "medium",
        "-crf", "18",
        "-pix_fmt", "yuv420p",
        "-r", "30",
        "-c:a", "aac",
        "-b:a", "192k",
        "-ar", "48000",
        "-ac", "2",
        "-movflags", "+faststart",
        "-t", "76.0",
        str(OUT_MP4),
    ]
    print("Encoding final MP4...")
    run_ffmpeg(ffmpeg_exe, encode_args)

    # 3. Verify output MP4 streams & audio energy
    probe_mp4 = subprocess.run(
        [ffmpeg_exe, "-hide_banner", "-i", str(OUT_MP4), "-af", "volumedetect", "-f", "null", "-"],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    print("--- FINAL MP4 VERIFICATION ---")
    size_bytes = OUT_MP4.stat().st_size
    print(f"FILE: {OUT_MP4}")
    print(f"SIZE: {size_bytes} bytes ({size_bytes / 1048576:.2f} MiB)")
    info_text = probe_mp4.stderr
    for line in info_text.splitlines():
        if any(k in line for k in ("Duration:", "Stream #", "mean_volume:", "max_volume:")):
            print(line.strip())

    assert "1920x1080" in info_text, "Expected 1920x1080 Full HD video stream"
    assert "30 fps" in info_text, "Expected 30 fps stream"
    assert "Audio: aac" in info_text, "Expected AAC audio stream"
    m_max = re.search(r"max_volume:\s*([-\d.]+)\s*dB", info_text)
    assert m_max is not None, "volumedetect max_volume missing"
    max_db = float(m_max.group(1))
    assert max_db > -40.0, f"Audio stream appears silent (max_volume={max_db} dB)"

    # 4. Extract 11 verification keyframes covering all acts
    for idx, ts in enumerate(KEYFRAME_TIMESTAMPS, start=1):
        kf_path = ARTIFACT_DIR / f"trailer_kf_{idx:02d}.png"
        run_ffmpeg(
            ffmpeg_exe,
            [
                "-y",
                "-hide_banner",
                "-loglevel", "error",
                "-ss", f"{ts:.2f}",
                "-i", str(OUT_MP4),
                "-frames:v", "1",
                str(kf_path),
            ],
        )
    print(f"Extracted {len(KEYFRAME_TIMESTAMPS)} keyframes to {ARTIFACT_DIR}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
