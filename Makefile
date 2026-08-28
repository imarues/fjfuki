TARGET=ChocoMulti
SDK=iphoneos
ARCHS=arm64
MIN_IOS=13.0
SRC=$(wildcard src/*.m src/*.mm)
RES=resources/config.json
OUT=build

.PHONY: all clean package
all:
	mkdir -p $(OUT)
	xcrun --sdk $(SDK) clang $(SRC) -o $(OUT)/$(TARGET).dylib -dynamiclib -arch $(ARCHS) -mios-version-min=$(MIN_IOS) \
		-fobjc-arc -fblocks -fobjc-runtime=ios-13.0 \
		-framework Foundation -framework UIKit -framework CoreGraphics -lc++ \
		-install_name @loader_path/$(TARGET).dylib \
		-Wl,-undefined,dynamic_lookup

package: all
	@echo "Built standalone $(OUT)/$(TARGET).dylib (config embedded)"

clean:
	rm -rf $(OUT)
