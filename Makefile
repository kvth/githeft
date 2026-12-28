# Shortcuts for scripts/build.sh and scripts/emulator.sh, which do the work
# (in podman). `make` lists the targets.
#
#   make serve                              build and run the web app
#   make serve LISTEN=0.0.0.0:8080 PASSWORD=secret
#   make serve DATA=/tmp/notes SERVE_ARGS='-sync-every 15m'

BUILD := scripts/build.sh
EMULATOR := scripts/emulator.sh

LISTEN ?= 127.0.0.1:8080
PASSWORD ?=
DATA ?=
SERVE_ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help toolchain gen go-android go-linux apk apk-debug apk-emulator linux web cli \
	analyze format test shell all serve run-linux emulator emulator-stop

help: ## list the targets
	@awk 'BEGIN { FS = ":.*## " } /^[a-z-]+:.*## / { printf "  %-14s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

toolchain: ## build the toolchain image
	$(BUILD) toolchain
gen: ## generate the Go and Dart code from proto/
	$(BUILD) gen
go-android: ## build libgitheft.so for Android
	$(BUILD) go-android
go-linux: ## build libgitheft.so for Linux
	$(BUILD) go-linux
apk: ## build the release APK for phones (arm64) into build/outputs/
	$(BUILD) apk
apk-debug: ## build the debug APK into build/outputs/
	$(BUILD) apk debug
apk-emulator: ## build the release APK for the emulator (x86_64) into build/outputs/
	$(BUILD) apk release x86_64
linux: ## build the Linux bundle into build/outputs/githeft-linux/
	$(BUILD) linux
web: ## build the web app into app/build/web
	$(BUILD) web
cli: ## build the githeft command into build/outputs/
	$(BUILD) cli
analyze: ## flutter analyze + dart format check
	$(BUILD) analyze
format: ## dart format the app's code
	$(BUILD) format
test: ## go test + flutter test
	$(BUILD) test
shell: ## a shell in the toolchain container
	$(BUILD) shell
all: ## build the APK, the Linux bundle, the web app and the command
	$(BUILD) apk linux web cli

serve: web cli ## build and run the web app (LISTEN, PASSWORD, DATA, SERVE_ARGS)
	$(if $(PASSWORD),GITHEFT_PASSWORD='$(PASSWORD)') \
		build/outputs/githeft $(if $(DATA),-data '$(DATA)') serve -web app/build/web -listen $(LISTEN) $(SERVE_ARGS)

run-linux: linux ## build and run the Linux app
	build/outputs/githeft-linux/githeft

emulator: apk-emulator ## build the APK and run it in the Android emulator
	$(EMULATOR) start
	$(EMULATOR) app
emulator-stop: ## shut the emulator down
	$(EMULATOR) stop
