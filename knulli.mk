# Knulli Fork - RG35XX Pro Optimized Build Configuration
# This file is gitignored and provides fork-specific build customizations
# without modifying the upstream Makefile.
#
# Usage:
#   make rg35xxpro-build    # Full build for RG35XX Pro
#   make rg35xxpro-shell    # Interactive shell in build container
#   make rg35xxpro-kernel   # Configure kernel interactively

# =============================================================================
# Build Performance Settings
# =============================================================================

# Use all available CPU cores
MAKE_JLEVEL := $(shell nproc)

# =============================================================================
# RG35XX Pro Device Aliases
# =============================================================================
# These provide semantic naming for the target device

.PHONY: rg35xxpro rg35xxpro-info

# Display RG35XX Pro build information
rg35xxpro-info:
	@echo "=========================================="
	@echo "Knulli RG35XX Pro Build Configuration"
	@echo "=========================================="
	@echo "Device:     Anbernic RG35XX Pro"
	@echo "SoC:        Allwinner H700 (Cortex-A53)"
	@echo "GPU:        Mali-G31 MP2"
	@echo "Display:    640x480 IPS"
	@echo ""
	@echo "Optimizations enabled:"
	@echo "  - Compiler: +crypto+crc extensions"
	@echo "  - Kernel:   250Hz timer (better frame pacing)"
	@echo "  - Kernel:   -O2 optimization (speed over size)"
	@echo "  - Kernel:   64MB CMA (GPU texture memory)"
	@echo "  - Kernel:   Deadline I/O scheduler"
	@echo "  - Kernel:   Debug options disabled"
	@echo ""
	@echo "Build targets:"
	@echo "  make rg35xxpro-build   - Full build"
	@echo "  make rg35xxpro-shell   - Interactive shell"
	@echo "  make rg35xxpro-kernel  - Kernel menuconfig"
	@echo "  make rg35xxpro-config  - Buildroot menuconfig"
	@echo "  make rg35xxpro-clean   - Clean build"
	@echo "  make rg35xxpro-flash DEV=/dev/sdX"
	@echo "=========================================="
