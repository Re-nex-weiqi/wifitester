#!/usr/bin/env bash
# 标准 Gradle Wrapper 启动脚本占位。
# 注意：gradle-wrapper.jar 是二进制文件，本包未附带。
#   - 直接用 build.sh / build.bat 编译的，脚本会自动从 Maven 中央库下载引导包，无需关心此文件；
#   - 想恢复标准 wrapper 的，在已装 gradle 的机器上执行一次： gradle wrapper --gradle-version 8.7
# これで gradlew 与 gradle-wrapper.jar 都会补齐。
set -e
cd "$(dirname "$0")"
JAR="gradle/wrapper/gradle-wrapper.jar"
if [ ! -f "$JAR" ]; then
  echo "[!] gradle-wrapper.jar 不存在，改用自动引导（等价于 build.sh）" >&2
  exec bash build.sh "$@"
fi
exec java -jar "$JAR" "$@"
