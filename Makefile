GENERATOR ?= Ninja
BUILD_ROOT ?= build
JOBS ?= $(shell nproc 2>/dev/null || echo 4)

RELEASE_DIR := $(BUILD_ROOT)/release
DEBUG_DIR   := $(BUILD_ROOT)/debug
ASAN_DIR    := $(BUILD_ROOT)/asan
TSAN_DIR    := $(BUILD_ROOT)/tsan

.PHONY: help release debug asan tsan test run clean distclean compile-db

help:
	@echo "Targets:"
	@echo "  make release      Configure & build Release binary (default)"
	@echo "  make debug        Configure & build Debug binary"
	@echo "  make asan         Configure & build with AddressSanitizer + UBSan"
	@echo "  make tsan         Configure & build with ThreadSanitizer"
	@echo "  make test         Run CTest on the Release build"
	@echo "  make run          Run the Release pfastc binary"
	@echo "  make compile-db   Symlink build/release/compile_commands.json to root"
	@echo "  make clean        Remove build artifacts"
	@echo "  make distclean    Same as clean (alias)"

release: $(RELEASE_DIR)/build.ninja
	cmake --build $(RELEASE_DIR) -j$(JOBS)

debug: $(DEBUG_DIR)/build.ninja
	cmake --build $(DEBUG_DIR) -j$(JOBS)

asan: $(ASAN_DIR)/build.ninja
	cmake --build $(ASAN_DIR) -j$(JOBS)
	ctest --test-dir $(ASAN_DIR) --output-on-failure

tsan: $(TSAN_DIR)/build.ninja
	cmake --build $(TSAN_DIR) -j$(JOBS)
	ctest --test-dir $(TSAN_DIR) --output-on-failure

$(RELEASE_DIR)/build.ninja: CMakeLists.txt
	cmake -S . -B $(RELEASE_DIR) -G $(GENERATOR) -DCMAKE_BUILD_TYPE=Release

$(DEBUG_DIR)/build.ninja: CMakeLists.txt
	cmake -S . -B $(DEBUG_DIR) -G $(GENERATOR) -DCMAKE_BUILD_TYPE=Debug

$(ASAN_DIR)/build.ninja: CMakeLists.txt
	cmake -S . -B $(ASAN_DIR) -G $(GENERATOR) -DCMAKE_BUILD_TYPE=Debug -DPFASTC_ENABLE_ASAN=ON

$(TSAN_DIR)/build.ninja: CMakeLists.txt
	cmake -S . -B $(TSAN_DIR) -G $(GENERATOR) -DCMAKE_BUILD_TYPE=Debug -DPFASTC_ENABLE_TSAN=ON

test: release
	ctest --test-dir $(RELEASE_DIR) --output-on-failure

run: release
	./$(RELEASE_DIR)/pfastc

compile-db: release
	ln -sf $(RELEASE_DIR)/compile_commands.json compile_commands.json

clean distclean:
	rm -rf $(BUILD_ROOT) compile_commands.json
