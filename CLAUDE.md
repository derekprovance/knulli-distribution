# KNULLI Linux - RG35XX Pro Fork

This is a fork of KNULLI Linux optimized specifically for the **Anbernic RG35XX Pro** handheld gaming device.

## Purpose

This fork provides performance-optimized builds targeting the RG35XX Pro (Allwinner H700 SoC, 4x Cortex-A53 @ 1.512GHz, Mali-G31 MP2 GPU). The optimizations focus on retro gaming performance including kernel tuning, compiler flags, and GPU memory configuration.

## Branch Strategy

| Branch | Purpose |
|--------|---------|
| `rg35xxpro` | **Development branch** - Contains RG35XX Pro-specific optimizations and customizations |
| `knulli-main` | **Upstream tracking** - Mirrors upstream KNULLI for rebasing and merging updates |

### Workflow

1. Development happens on `rg35xxpro`
2. Upstream updates are fetched to `knulli-main`
3. Rebase or merge `knulli-main` into `rg35xxpro` to incorporate upstream changes
4. Resolve conflicts in fork-owned files (see below)

## RG35XX Pro-Specific Files

These files are **owned by this fork** and should not be overwritten by upstream merges:

### Board Configuration
- `configs/knulli-rg35xxpro.board` - Main board defconfig with optimized compiler flags and build settings

### Kernel Config Fragments
- `board/batocera/allwinner/h700/linux-rg35xxpro-perf.config` - Performance optimizations (250Hz timer, -O2, 64MB CMA, deadline scheduler)
- `board/batocera/allwinner/h700/linux-rg35xxpro-nodebug.config` - Debug removal for production builds

### Device-Specific Files
- `board/batocera/allwinner/h700/rg35xx-pro/` - Device overlay, boot config, bootlogo

## Build Instructions

### Prerequisites

Standard Buildroot/KNULLI build environment. See upstream KNULLI documentation for host dependencies.

### Building

```bash
# Configure for RG35XX Pro
make rg35xxpro-config

# Build the image
make

# Output will be in output/images/
```

### Building a Single Package

```bash
# Build a specific package (e.g. retroarch)
make rg35xxpro-pkg PKG=retroarch

# Force a clean rebuild (re-extracts source and re-applies patches)
make rg35xxpro-pkg PKG=retroarch-dirclean && make rg35xxpro-pkg PKG=retroarch
```

### Verifying Build Configuration

After running `make rg35xxpro-config`, verify the configuration:

```bash
# Check that only RG35XX Pro images will be built
grep BR2_TARGET_BATOCERA_IMAGES output/.config
# Should show: BR2_TARGET_BATOCERA_IMAGES="allwinner/h700/rg35xx-pro"

# Check kernel fragments are applied
grep CONFIG_FRAGMENT_FILES output/.config
```

## Key Optimizations

### Compiler Flags (`BR2_TARGET_OPTIMIZATION`)
- `-mcpu=cortex-a53+crypto+crc` - Enable ARMv8 crypto and CRC extensions
- `-mtune=cortex-a53` - Tune for Cortex-A53 pipeline
- `-fomit-frame-pointer` - Free register for general use

### Kernel Performance (`linux-rg35xxpro-perf.config`)
- **250Hz timer** - Better 60fps frame pacing (4ms granularity)
- **-O2 optimization** - Speed over size
- **64MB CMA** - Adequate GPU texture memory for demanding emulators
- **Deadline I/O scheduler** - Optimized for flash storage
- **Schedutil governor** - Power-efficient frequency scaling

### Debug Removal (`linux-rg35xxpro-nodebug.config`)
- Disables kernel debug options for reduced overhead
- Smaller kernel image, faster boot

## Upstream Files (Do Not Modify)

These files come from upstream KNULLI and should generally not be modified in this fork:

- `board/batocera/allwinner/h700/linux-sunxi64-legacy.config` - Base kernel config
- `package/batocera/` - Batocera packages (unless fork-specific patches needed)
- Core Buildroot files and packages

## Merge Conflict Resolution

When merging upstream changes:

1. **Fork-owned files**: Keep fork versions, manually integrate any relevant upstream changes
2. **Upstream files**: Accept upstream changes
3. **Shared files with fork modifications**: Carefully merge, preserving fork optimizations

## Hardware Reference

- **SoC**: Allwinner H700 (sun50iw9)
- **CPU**: 4x ARM Cortex-A53 @ 1.512GHz
- **GPU**: Mali-G31 MP2
- **RAM**: 1GB DDR4
- **Display**: 640x480 IPS
- **Storage**: MicroSD (TF1 for system, TF2 for games)
