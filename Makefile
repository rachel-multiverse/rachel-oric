# Rachel Oric Atmos Client Makefile

XA ?= xa
OSDK ?= osdk-build

BUILD_DIR = build
SRC_DIR = src

TARGET = $(BUILD_DIR)/rachel.tap

.PHONY: all test clean

all: $(BUILD_DIR) $(TARGET)
	@echo "Built: $(TARGET)"

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(TARGET): $(SRC_DIR)/main.asm $(SRC_DIR)/*.asm $(SRC_DIR)/net/*.asm
	cd $(SRC_DIR) && $(XA) -o ../$(BUILD_DIR)/rachel.bin main.asm && \
	(cd ../$(BUILD_DIR) && header rachel.bin rachel.tap 2>/dev/null || cp rachel.bin rachel.tap)

test:
	python3 -m unittest discover -s tests -v

clean:
	rm -rf $(BUILD_DIR)
