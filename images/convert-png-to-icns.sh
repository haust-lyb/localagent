#!/bin/bash

# 将 logo.png 转换为 macOS 可用的 logo.icns 格式
# 用法：cd images 目录后执行 ./convert-png-to-icns.sh

set -e

PNG_FILE="logo.png"
ICNS_FILE="logo.icns"
ICONSET_DIR="localagent.iconset"

if [ ! -f "$PNG_FILE" ]; then
    echo "错误: 未找到 $PNG_FILE，请确保此脚本放在 png 文件同级目录下"
    exit 1
fi

echo "正在生成 .iconset..."
mkdir -p "$ICONSET_DIR"

sips -z 16 16     "$PNG_FILE" --out "$ICONSET_DIR/icon_16x16.png"
sips -z 32 32     "$PNG_FILE" --out "$ICONSET_DIR/icon_16x16@2x.png"
sips -z 32 32     "$PNG_FILE" --out "$ICONSET_DIR/icon_32x32.png"
sips -z 64 64     "$PNG_FILE" --out "$ICONSET_DIR/icon_32x32@2x.png"
sips -z 128 128   "$PNG_FILE" --out "$ICONSET_DIR/icon_128x128.png"
sips -z 256 256   "$PNG_FILE" --out "$ICONSET_DIR/icon_128x128@2x.png"
sips -z 256 256   "$PNG_FILE" --out "$ICONSET_DIR/icon_256x256.png"
sips -z 512 512   "$PNG_FILE" --out "$ICONSET_DIR/icon_256x256@2x.png"
sips -z 512 512   "$PNG_FILE" --out "$ICONSET_DIR/icon_512x512.png"
sips -z 1024 1024 "$PNG_FILE" --out "$ICONSET_DIR/icon_512x512@2x.png"

echo "正在生成 $ICNS_FILE..."
iconutil -c icns "$ICONSET_DIR" -o "$ICNS_FILE"

rm -rf "$ICONSET_DIR"

echo "完成: $ICNS_FILE 已生成"
