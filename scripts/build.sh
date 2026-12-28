#!/usr/bin/env bash
#
# Builds Githeft inside the toolchain container (Containerfile), so Flutter,
# the Android SDK/NDK and Go never touch the host. The checkout is mounted at
# /src; Gradle, pub and Go caches live in podman volumes between runs.
#
# Usage: scripts/build.sh <command>...
#   toolchain        build the toolchain image (cached after the first run)
#   gen              generate the Go and Dart code from proto/
#   go-android [abi...]  build libgitheft.so into the app for these ABIs
#                    (arm64-v8a, x86_64, armeabi-v7a; all three by default)
#   go-linux         build libgitheft.so for the Linux bundle
#   apk [debug] [abi...]  build the Android APK (release by default, signed
#                    with a throwaway local key) into build/outputs/: the
#                    release for phones (arm64-v8a), debug for phones and the
#                    emulator (arm64-v8a, x86_64); with ABIs given,
#                    githeft-<mode>-<abi>.apk (apk release x86_64 for the
#                    emulator)
#   linux            build the Linux bundle into build/outputs/githeft-linux/
#   web              build the web app into app/build/web (serve it with
#                    `githeft serve -web app/build/web`)
#   cli              build the githeft command into build/outputs/
#   analyze          flutter analyze + dart format check
#   format           dart format the app's code
#   test             go test + flutter test
#   shell            a shell in the container
#
# Example: scripts/build.sh gen go-android apk

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

IMAGE=localhost/githeft-toolchain
NDK_VERSION=28.2.13676358
ANDROID_API=24
OUT=build/outputs

die() { echo "error: $*" >&2; exit 1; }

in_container() {
  podman image exists "$IMAGE" || cmd_toolchain
  local tty=()
  [ -t 0 ] && tty=(-it)
  podman run --rm "${tty[@]}" --ulimit nofile=65536:65536 \
    -v "$REPO_ROOT:/src:Z" \
    -v githeft-gradle:/root/.gradle \
    -v githeft-android:/root/.android \
    -v githeft-pub:/root/.pub-cache \
    -v githeft-gomod:/opt/go/pkg/mod \
    -v githeft-gocache:/root/.cache/go-build \
    -w /src \
    "$IMAGE" bash -euo pipefail -c "$1"
}

cmd_toolchain() {
  echo "==> Building the toolchain image (cached after the first run)"
  podman build --ulimit nofile=65536:65536 -f Containerfile --target toolchain -t "$IMAGE" .
}

cmd_gen() {
  # buf and the Go plugins run on the host (go install, see README);
  # protoc-gen-dart comes from the container (scripts/protoc-gen-dart).
  echo "==> Generating Go and Dart code"
  podman image exists "$IMAGE" || cmd_toolchain
  PATH="$(go env GOPATH)/bin:$PATH"
  command -v buf >/dev/null || die "buf missing: go install github.com/bufbuild/buf/cmd/buf@latest"
  buf lint
  buf generate --template buf.gen.go.yaml
  buf generate --template buf.gen.dart.yaml 2> >(grep -v -e 'as root' -e 'superuser' -e '^ *$' -e '^ */$' -e '📎' >&2)
}

cmd_go_android() {
  local abis="${*:-arm64-v8a x86_64 armeabi-v7a}"
  echo "==> Building libgitheft.so for Android ($abis)"
  # One go build per ABI, side by side: each links on its own.
  in_container "
    tc=/opt/android-sdk/ndk/$NDK_VERSION/toolchains/llvm/prebuilt/linux-x86_64/bin
    build() {
      case \$1 in
        arm64-v8a) arch=arm64 triple=aarch64-linux-android ;;
        x86_64) arch=amd64 triple=x86_64-linux-android ;;
        armeabi-v7a) arch=arm triple=armv7a-linux-androideabi ;;
        *) echo \"unknown ABI \$1\" >&2; return 1 ;;
      esac
      out=app/android/app/src/main/jniLibs/\$1
      mkdir -p \$out
      CGO_ENABLED=1 GOOS=android GOARCH=\$arch GOARM=7 CC=\$tc/\${triple}$ANDROID_API-clang \
        go build -buildmode=c-shared -trimpath \
          -ldflags '-s -w -extldflags=-Wl,-z,max-page-size=16384' \
          -o \$out/libgitheft.so ./ffi
      rm -f \$out/libgitheft.h
      echo \"    \$1: \$(du -h \$out/libgitheft.so | cut -f1)\"
    }
    pids=()
    for abi in $abis; do build \$abi & pids+=(\$!); done
    failed=0
    for p in \${pids[@]}; do wait \$p || failed=1; done
    exit \$failed"
}

cmd_go_linux() {
  echo "==> Building libgitheft.so for Linux"
  in_container '
    CGO_ENABLED=1 CC=clang go build -buildmode=c-shared -trimpath -ldflags "-s -w" -o build/go/linux-x64/libgitheft.so ./ffi
    rm -f build/go/linux-x64/libgitheft.h'
}

# platform turns an Android ABI into Flutter's name for it.
platform() {
  case $1 in
    arm64-v8a) echo android-arm64 ;;
    x86_64) echo android-x64 ;;
    armeabi-v7a) echo android-arm ;;
    *) die "unknown ABI $1 (arm64-v8a, x86_64 or armeabi-v7a)" ;;
  esac
}

cmd_apk() {
  local mode=$1
  shift
  # Phones are arm64; the emulator is x86_64. Other ABIs given make an APK
  # named after them.
  local abis=("$@") name=githeft-$mode
  if [ ${#abis[@]} -eq 0 ]; then
    if [ "$mode" = release ]; then abis=(arm64-v8a); else abis=(arm64-v8a x86_64); fi
  else
    name+=$(printf -- '-%s' "${abis[@]}")
  fi
  local platforms=() abi
  for abi in "${abis[@]}"; do platforms+=("$(platform "$abi")"); done
  platforms=$(IFS=,; echo "${platforms[*]}")
  cmd_go_android "${abis[@]}"
  echo "==> Building the $mode APK (${abis[*]})"
  # Signed with the debug key from the githeft-android volume, so each build
  # installs over the previous one.
  in_container "
    export PUB_CACHE=/root/.pub-cache
    cd app
    printf 'flutter.sdk=/opt/flutter\nsdk.dir=/opt/android-sdk\n' > android/local.properties
    flutter pub get
    flutter build apk --$mode --target-platform $platforms
    mkdir -p ../$OUT
    cp build/app/outputs/flutter-apk/app-$mode.apk ../$OUT/$name.apk"
  echo "==> $OUT/$name.apk"
}

cmd_linux() {
  cmd_go_linux
  echo "==> Building the Linux bundle"
  in_container "
    export PUB_CACHE=/root/.pub-cache
    cd app
    flutter pub get
    flutter build linux --release
    rm -rf ../$OUT/githeft-linux
    mkdir -p ../$OUT
    cp -r build/linux/x64/release/bundle ../$OUT/githeft-linux
    # The command next to the app runs the background sync timer.
    cd ..
    CGO_ENABLED=0 go build -trimpath -ldflags '-s -w' -o $OUT/githeft-linux/githeft-cli ./cmd/githeft"
  echo "==> $OUT/githeft-linux/githeft"
}

cmd_web() {
  echo "==> Building the web app"
  in_container '
    export PUB_CACHE=/root/.pub-cache
    cd app
    flutter pub get
    # Flutter keeps the web plugin registrant of an earlier build and does
    # not regenerate it when plugins are added, so new plugins would be
    # missing on the web. dart2js compiles everything anyway.
    for stamp in .dart_tool/flutter_build/*/dart2js.stamp; do
      [ -e "$stamp" ] && rm -rf "$(dirname "$stamp")"
    done
    flutter build web --release --no-web-resources-cdn'
  echo "==> app/build/web"
}

cmd_cli() {
  echo "==> Building the githeft command"
  in_container "CGO_ENABLED=0 go build -trimpath -ldflags '-s -w' -o $OUT/githeft ./cmd/githeft"
  echo "==> $OUT/githeft"
}

cmd_analyze() {
  in_container '
    export PUB_CACHE=/root/.pub-cache
    cd app
    flutter pub get >/dev/null
    flutter analyze
    dart format --output=none --set-exit-if-changed lib/main.dart lib/state.dart lib/backend lib/markdown lib/platform lib/screens lib/widgets test'
}

cmd_format() {
  in_container '
    export PUB_CACHE=/root/.pub-cache
    cd app
    dart format lib/main.dart lib/state.dart lib/backend lib/markdown lib/platform lib/screens lib/widgets test'
}

cmd_test() {
  in_container '
    go test ./...
    export PUB_CACHE=/root/.pub-cache
    cd app
    flutter pub get >/dev/null
    flutter test'
}

is_abi() { case $1 in arm64-v8a | x86_64 | armeabi-v7a) true ;; *) false ;; esac; }

[ $# -gt 0 ] || { awk 'NR > 2 && /^#/ { sub(/^# ?/, ""); print; next } NR > 2 { exit }' "$0"; exit 1; }
while [ $# -gt 0 ]; do
  command=$1
  shift
  case "$command" in
    toolchain) cmd_toolchain ;;
    gen) cmd_gen ;;
    go-android)
      abis=()
      while [ $# -gt 0 ] && is_abi "$1"; do abis+=("$1"); shift; done
      cmd_go_android "${abis[@]}" ;;
    go-linux) cmd_go_linux ;;
    apk)
      mode=release
      if [ "${1:-}" = debug ] || [ "${1:-}" = release ]; then mode=$1; shift; fi
      abis=()
      while [ $# -gt 0 ] && is_abi "$1"; do abis+=("$1"); shift; done
      cmd_apk "$mode" "${abis[@]}" ;;
    linux) cmd_linux ;;
    web) cmd_web ;;
    cli) cmd_cli ;;
    analyze) cmd_analyze ;;
    format) cmd_format ;;
    test) cmd_test ;;
    shell) in_container bash ;;
    *) die "unknown command $command" ;;
  esac
done
