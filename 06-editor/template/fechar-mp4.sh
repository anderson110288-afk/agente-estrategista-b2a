#!/usr/bin/env bash
# Fecha o MP4 final: vídeo gravado do template (WebM) + narração (MP3/WAV).
# Uso: ./fechar-mp4.sh gravacao.webm narracao.mp3 saida.mp4
# Sem narração ainda? Gere uma voz sintética em português ou grave a voz;
# o template sozinho não inventa áudio.
set -euo pipefail
VIDEO="${1:?uso: fechar-mp4.sh gravacao.webm narracao.mp3 saida.mp4}"
AUDIO="${2:?uso: fechar-mp4.sh gravacao.webm narracao.mp3 saida.mp4}"
SAIDA="${3:-b2a-video-final.mp4}"
ffmpeg -y -i "$VIDEO" -i "$AUDIO" \
  -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p" \
  -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 160k -shortest "$SAIDA"
echo "Pronto: $SAIDA"
echo "Confira em celular real e passe no checklist antes de mostrar para aprovação."
