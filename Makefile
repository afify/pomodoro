APP     := build/Pomo.app
ICONSET := build/Pomo.iconset
DEST    ?= /Applications
TARGET   = $(DEST)/Pomo.app
# macOS ties login items to the signature. An ad hoc one ("-")
# changes on every build and gets refused, so use your own certificate if you have one.
CERT    := $(shell security find-identity -v -p codesigning | awk '/Apple Development/ {print $$2; exit}')
SIGN    ?= $(or $(CERT),-)
# Just after a copy quits, macOS can refuse to open the next one. Try once more.
OPEN     = open "$(1)" 2>/dev/null || { sleep 1; open "$(1)"; }

.SILENT:
.PHONY: all app run quit test install uninstall clean

all: app

# "-w" hides the linker's warnings about test folders that Apple's command line
# tools don't include. Compiler warnings still show.
app: build/Pomo.icns
	echo "Building Pomo"
	swift build -c release --quiet -Xlinker -w
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp .build/release/Pomo $(APP)/Contents/MacOS/Pomo
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	cp build/Pomo.icns $(APP)/Contents/Resources/Pomo.icns
	codesign --force --sign "$(SIGN)" $(APP)

build/Pomo.icns: Scripts/icon.swift
	swift Scripts/icon.swift $(ICONSET)
	iconutil -c icns -o $@ $(ICONSET)

run: app quit
	$(call OPEN,$(APP))

# macOS won't open a second copy, so the running one has to go first.
quit:
	if pkill -x Pomo; then while pgrep -x Pomo >/dev/null; do sleep 0.1; done; fi

test:
	swift test

# A clean build that replaces the old app. Your settings are kept. The app is
# moved, not copied, so the Mac never sees two Pomos.
install:
	$(MAKE) clean
	$(MAKE) app
	$(MAKE) quit
	rm -rf "$(TARGET)"
	mv $(APP) "$(TARGET)"
	$(call OPEN,$(TARGET))
	echo "Installed $(TARGET)"

uninstall: quit
	if [ -d "$(TARGET)" ]; then "$(TARGET)/Contents/MacOS/Pomo" --remove-login-item; fi
	rm -rf "$(TARGET)"

clean:
	rm -rf .build build
