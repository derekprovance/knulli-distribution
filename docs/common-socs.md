# Common SoC Specifications

Reference for hardware specifications when architecting compilation optimizations.

## Allwinner SoCs

### H700 (Used in RG35XX series)
- **CPU**: Quad-core ARM Cortex-A53 @ 1.5GHz
- **Architecture**: ARMv8-A (64-bit capable, often runs 32-bit)
- **GPU**: Mali-G31 MP2 (Bifrost architecture)
- **GPU Driver**: Panfrost (open-source) or Mali blob
- **Memory**: LPDDR4, varies by device (512MB-1GB typical)
- **Optimal -mcpu**: `cortex-a53`
- **Optimal -mtune**: `cortex-a53`
- **SIMD**: NEON, crypto extensions
- **FPU**: `-mfpu=neon-fp-armv8` or `-mfpu=crypto-neon-fp-armv8`

### H616 (Orange Pi Zero 2, etc.)
- **CPU**: Quad-core ARM Cortex-A53 @ 1.5GHz
- **Architecture**: ARMv8-A
- **GPU**: Mali-G31 MP2
- **Optimal -mcpu**: `cortex-a53`
- **SIMD**: NEON

### A64 (Pine64, etc.)
- **CPU**: Quad-core ARM Cortex-A53 @ 1.152GHz
- **Architecture**: ARMv8-A
- **GPU**: Mali-400 MP2
- **Optimal -mcpu**: `cortex-a53`

## Rockchip SoCs

### RK3566 (RG353 series, RG503)
- **CPU**: Quad-core ARM Cortex-A55 @ 1.8GHz
- **Architecture**: ARMv8.2-A
- **GPU**: Mali-G52 2EE (Valhall architecture)
- **Optimal -mcpu**: `cortex-a55`
- **Optimal -mtune**: `cortex-a55`
- **SIMD**: NEON, dotprod (ARMv8.2)
- **Notes**: Supports `-march=armv8.2-a+dotprod+fp16`

### RK3326 (RG351 series, Odroid Go Advance)
- **CPU**: Quad-core ARM Cortex-A35 @ 1.3GHz
- **Architecture**: ARMv8-A
- **GPU**: Mali-G31 MP2
- **Optimal -mcpu**: `cortex-a35`
- **Optimal -mtune**: `cortex-a35`
- **SIMD**: NEON

### RK3588 (High-end SBCs)
- **CPU**: Quad-core Cortex-A76 @ 2.4GHz + Quad-core Cortex-A55 @ 1.8GHz
- **Architecture**: ARMv8.2-A
- **GPU**: Mali-G610 MP4
- **Optimal -mcpu**: `cortex-a76.cortex-a55` (big.LITTLE)
- **Notes**: Consider separate optimization paths for big/little cores

## Amlogic SoCs

### S905X3 (Odroid C4, etc.)
- **CPU**: Quad-core ARM Cortex-A55 @ 2.0GHz
- **Architecture**: ARMv8.2-A
- **GPU**: Mali-G31 MP2
- **Optimal -mcpu**: `cortex-a55`
- **SIMD**: NEON, dotprod

### S922X (Odroid N2)
- **CPU**: Quad-core Cortex-A73 @ 1.8GHz + Dual-core Cortex-A53 @ 1.9GHz
- **Architecture**: ARMv8-A
- **GPU**: Mali-G52 MP6
- **Optimal -mcpu**: `cortex-a73.cortex-a53`

## ARM Cortex Core Comparison

| Core | Architecture | Features | Typical Use |
|------|--------------|----------|-------------|
| Cortex-A35 | ARMv8-A | NEON, basic | Ultra-low power |
| Cortex-A53 | ARMv8-A | NEON, crypto | Mainstream efficiency |
| Cortex-A55 | ARMv8.2-A | NEON, dotprod, fp16 | Modern efficiency |
| Cortex-A72 | ARMv8-A | NEON, crypto | Performance |
| Cortex-A73 | ARMv8-A | NEON, crypto | High performance |
| Cortex-A76 | ARMv8.2-A | NEON, dotprod, fp16, sve | High performance |

## Mali GPU Reference

| GPU | Architecture | Shader Cores | Driver Options |
|-----|--------------|--------------|----------------|
| Mali-400 | Utgard | 1-4 | Lima (open) |
| Mali-G31 | Bifrost | 1-2 | Panfrost (open), Mali blob |
| Mali-G52 | Valhall | 1-8 | Panfrost (open), Mali blob |
| Mali-G610 | Valhall | 4-6 | Panfrost (WIP), Mali blob |

## Cross-Compilation Toolchain Notes

**For 32-bit ARM targets (armhf)**:
```
-march=armv8-a -mfloat-abi=hard -mfpu=neon-fp-armv8
```

**For 64-bit ARM targets (aarch64)**:
```
-march=armv8-a (or armv8.2-a for newer cores)
```

**Important**: When cross-compiling, never use `-march=native`. Always specify the exact target architecture.
