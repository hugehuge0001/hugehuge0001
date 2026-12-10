#!/usr/bin/env bash
# 视频转码流水线核心脚本
# 支持预设: web-h264 / web-h265 / compress-720p / audio-mp3 / thumbnail
set -euo pipefail

PRESET="${PRESET:-web-h264}"
CRF="${CRF:-23}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INPUT_DIR="$ROOT/input"
OUT_DIR="$ROOT/output"

mkdir -p "$OUT_DIR"

echo "=== 转码参数 ==="
echo "预设: $PRESET | CRF: $CRF"
echo "输入目录: $INPUT_DIR"
echo "输出目录: $OUT_DIR"

# 收集支持的视频文件
shopt -s nullglob nocaseglob
FILES=("$INPUT_DIR"/*.mp4 "$INPUT_DIR"/*.mov "$INPUT_DIR"/*.mkv \
       "$INPUT_DIR"/*.avi "$INPUT_DIR"/*.webm "$INPUT_DIR"/*.flv \
       "$INPUT_DIR"/*.m4v "$INPUT_DIR"/*.ts "$INPUT_DIR"/*.wmv)
shopt -u nullglob nocaseglob

if [ "${#FILES[@]}" -eq 0 ]; then
  echo "未在 input/ 找到视频文件，退出。"
  exit 0
fi

echo "找到 ${#FILES[@]} 个视频文件"

encode() {
  local src="$1"
  local base
  base="$(basename "$src")"
  local name="${base%.*}"
  local out=""

  echo "----------------------------------------"
  echo "处理: $base"

  case "$PRESET" in
    web-h264)
      # 通用网页/微信播放：H.264 + AAC，faststart 便于边下边播
      out="$OUT_DIR/${name}_h264.mp4"
      ffmpeg -hide_banner -loglevel error -stats -y -i "$src" \
        -c:v libx264 -preset medium -crf "$CRF" -pix_fmt yuv420p \
        -c:a aac -b:a 128k -movflags +faststart "$out"
      ;;
    web-h265)
      # H.265/HEVC：同画质体积更小，部分老设备兼容性略差
      out="$OUT_DIR/${name}_h265.mp4"
      ffmpeg -hide_banner -loglevel error -stats -y -i "$src" \
        -c:v libx265 -preset medium -crf "$((CRF + 4))" -pix_fmt yuv420p \
        -c:a aac -b:a 128k -tag:v hvc1 -movflags +faststart "$out"
      ;;
    compress-720p)
      # 极限压缩：缩放到 720p，适合分享/存档
      out="$OUT_DIR/${name}_720p.mp4"
      ffmpeg -hide_banner -loglevel error -stats -y -i "$src" \
        -vf "scale='min(1280,iw)':-2" \
        -c:v libx264 -preset slow -crf 28 -pix_fmt yuv420p \
        -c:a aac -b:a 96k -movflags +faststart "$out"
      ;;
    audio-mp3)
      # 仅提取音频
      out="$OUT_DIR/${name}.mp3"
      ffmpeg -hide_banner -loglevel error -stats -y -i "$src" \
        -vn -c:a libmp3lame -q:a 2 "$out"
      ;;
    thumbnail)
      # 取第 3 秒封面帧
      out="$OUT_DIR/${name}_cover.jpg"
      ffmpeg -hide_banner -loglevel error -y -ss 00:00:03 -i "$src" \
        -frames:v 1 -q:v 2 "$out"
      ;;
    *)
      echo "未知预设: $PRESET" >&2
      exit 1
      ;;
  esac

  echo "完成: $(basename "$out")"
  ls -lh "$out"
}

for f in "${FILES[@]}"; do
  encode "$f"
done

echo "========================================"
echo "全部完成。产物列表:"
ls -lh "$OUT_DIR"
