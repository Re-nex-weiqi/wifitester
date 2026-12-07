#!/usr/bin/env bash
# ============================================================
#  WiFi 产测台 —— 一键编译脚本
#  用法：
#    1) 先自己装好 JDK 17（见 编译文档.md）
#    2) 在本目录执行：  bash build.sh
#  产物： app/build/outputs/apk/debug/app-debug.apk
# ============================================================
set -e

RED='\033[0;31m'; GRN='\033[0;32m'; YEL='\033[1;33m'; BLU='\033[0;36m'; NC='\033[0m'

info()  { echo -e "${BLU}[i]${NC} $1"; }
ok()    { echo -e "${GRN}[✔]${NC} $1"; }
warn()  { echo -e "${YEL}[!]${NC} $1"; }
die()   { echo -e "${RED}[✘]${NC} $1"; exit 1; }

cd "$(dirname "$0")"
PROJECT_DIR="$(pwd)"
GRADLE_VER="8.7"

echo "=============================================="
echo "   WiFi 产测台 编译脚本   Android 14 / SDK 34"
echo "=============================================="
echo "项目目录: $PROJECT_DIR"
echo

# ---------- 1. 检查 JDK ----------
if ! command -v java >/dev/null 2>&1; then
  die "没找到 java。请先装 JDK 17：https://adoptium.net/temurin/releases/?version=17"
fi
JAVA_VER="$(java -version 2>&1 | head -1)"
info "当前 Java: $JAVA_VER"
if ! echo "$JAVA_VER" | grep -Eq '"(17|21|22|23|24)(\.|")'; then
  warn "推荐使用 JDK 17，当前版本可能不兼容 AGP 8.5.2，如编译失败请先换 JDK 17"
fi

# ---------- 2. 处理 gradlew ----------
WRAPPER_JAR="gradle/wrapper/gradle-wrapper.jar"
if [ -f "gradlew" ] && [ -f "$WRAPPER_JAR" ]; then
  info "使用自带的 Gradle Wrapper"
  chmod +x gradlew
  RUNNER="./gradlew"
else
  warn "缺少 gradle-wrapper.jar，改从 Maven 拉取 wrapper 引导包…"
  RUNNER="$PROJECT_DIR/gradlew-boot.sh"
  cat > "$RUNNER" <<'BOOT'
#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
M2="$HOME/.m2/repository/org/gradle/gradle-wrapper"
JAR="$HOME/.gradle/wrapper/bootstrap.jar"
if [ ! -f "$JAR" ]; then
  mkdir -p "$(dirname "$JAR")"
  BASE="https://repo1.maven.org/maven2/org/gradle/gradle-wrapper"
  for V in 8.7 8.5 8.4; do
    echo "[i] 尝试下载 gradle-wrapper-$V.jar ..."
    if curl -fL --retry 3 -o "$JAR" "$BASE/$V/gradle-wrapper-$V.jar"; then
      echo "[✔] 下载成功：$V"; break
    fi
  done
  [ -f "$JAR" ] || { echo "[✘] wrapper 引导包下载失败，请检查网络或手动放置 gradle/wrapper/gradle-wrapper.jar"; exit 1; }
fi
exec java -jar "$JAR" "$@"
BOOT
  chmod +x "$RUNNER"
fi

# ---------- 3. 编译 ----------
info "开始编译（首次会下载 Gradle 与依赖，约 300MB，请耐心等）…"
echo
if "$RUNNER" :app:assembleDebug --stacktrace --no-daemon; then
  echo
  APK="app/build/outputs/apk/debug/app-debug.apk"
  if [ -f "$APK" ]; then
    ok "编译完成！"
    echo
    echo "  APK 路径: $PROJECT_DIR/$APK"
    echo "  文件大小: $(du -h "$APK" | cut -f1)"
    echo
    echo "  安装到已连接的手机："
    echo "    adb install -r $APK"
    echo
    cp "$APK" "$PROJECT_DIR/WifiTester-v1.2.0-debug.apk"
    ok "已另存一份：WifiTester-v1.2.0-debug.apk，可直接发到手机安装"
  fi
else
  die "编译失败。请把上面红色报错整段发我。"
fi
