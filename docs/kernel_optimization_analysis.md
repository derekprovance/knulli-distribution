# Knulli H700 Kernel Optimization Analysis

## Current Configuration Summary (Linux 4.9.170)

### What's Good ✅
| Setting | Current Value | Assessment |
|---------|--------------|------------|
| `CONFIG_NO_HZ_IDLE=y` | Enabled | Good for battery |
| `CONFIG_HIGH_RES_TIMERS=y` | Enabled | Good for emulation timing |
| `CONFIG_PREEMPT=y` | Full preemption | Good for latency |
| `CONFIG_CPU_FREQ_GOV_SCHEDUTIL=y` | Available | Modern governor available |
| `CONFIG_CPU_FREQ_GOV_PERFORMANCE=y` | Available | Gaming mode available |
| `CONFIG_DEVFREQ_THERMAL=y` | Enabled | GPU thermal management |
| `CONFIG_ARM_CPUIDLE=y` | Enabled | Good for battery |
| `CONFIG_ZSMALLOC=y` | Enabled | Memory efficient |

### What Needs Optimization ⚠️

| Setting | Current | Recommended | Impact |
|---------|---------|-------------|--------|
| `CONFIG_HZ=100` | HZ_100 | HZ_250 | **High** - Better frame pacing for 50/60Hz games |
| `CONFIG_CC_OPTIMIZE_FOR_SIZE=y` | -Os | -O2 | **High** - Trade size for speed |
| `CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y` | Performance | Schedutil | **Medium** - Better efficiency when idle |
| `CONFIG_DEBUG_INFO=y` | Enabled | Disabled | **Medium** - Smaller kernel, faster boot |
| `CONFIG_DEBUG_KERNEL=y` | Enabled | Disabled | **Medium** - Removes debug overhead |
| `CONFIG_DEBUG_VM=y` | Enabled | Disabled | **Medium** - VM subsystem overhead |
| `CONFIG_DEBUG_PREEMPT=y` | Enabled | Disabled | **Medium** - Preemption debug overhead |
| `CONFIG_DEBUG_MUTEXES=y` | Enabled | Disabled | **Low** - Mutex debug overhead |
| `CONFIG_SCHED_DEBUG=y` | Enabled | Disabled | **Low** - Scheduler debug |
| `CONFIG_SCHEDSTATS=y` | Enabled | Disabled | **Low** - Stats collection overhead |
| `CONFIG_TIMER_STATS=y` | Enabled | Disabled | **Low** - Timer stats overhead |
| `CONFIG_PROFILING=y` | Enabled | Disabled | **Low** - Profiling overhead |
| `CONFIG_FRAME_POINTER=y` | Enabled | Consider keeping | **Low** - Debugging aid |
| `CONFIG_DYNAMIC_DEBUG=y` | Enabled | Disabled | **Low** - Dynamic debug overhead |
| `CONFIG_PM_DEBUG=y` | Enabled | Disabled | **Low** - PM debug overhead |
| `CONFIG_PM_ADVANCED_DEBUG=y` | Enabled | Disabled | **Low** - PM advanced debug |
| `CONFIG_CMA_SIZE_MBYTES=16` | 16MB | 64MB | **Medium** - More contiguous memory for GPU |
| `CONFIG_KALLSYMS_ALL=y` | Enabled | Disabled | **Low** - Smaller kernel |

### Missing Optimizations 🔧

| Setting | Recommendation | Reason |
|---------|---------------|--------|
| `CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y` | Enable | Use -O2 instead of -Os |
| `CONFIG_SCHED_MC=y` | Already enabled | Good |
| `CONFIG_CPU_IDLE_GOV_TEO` | Consider if available | Better idle predictions |

---

## Detailed Optimization Diff

### Section 1: Compiler Optimization (HIGH IMPACT)

```diff
# Current: Optimized for size (-Os)
- # CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE is not set
- CONFIG_CC_OPTIMIZE_FOR_SIZE=y

# Recommended: Optimized for performance (-O2)
+ CONFIG_CC_OPTIMIZE_FOR_PERFORMANCE=y
+ # CONFIG_CC_OPTIMIZE_FOR_SIZE is not set
```

**Rationale**: -O2 produces faster code than -Os. For an emulation device, execution speed is more important than binary size. The kernel size increase (~10-15%) is negligible on a device with 1GB RAM.

### Section 2: Timer Frequency (HIGH IMPACT)

```diff
# Current: 100Hz (10ms granularity)
- CONFIG_HZ_100=y
- # CONFIG_HZ_250 is not set
- CONFIG_HZ=100

# Recommended: 250Hz (4ms granularity)
+ # CONFIG_HZ_100 is not set
+ CONFIG_HZ_250=y
+ CONFIG_HZ=250
```

**Rationale**: 
- 100Hz = 10ms timer resolution = poor for 60fps games (16.67ms frames)
- 250Hz = 4ms timer resolution = divides evenly into 50Hz (PAL) and 60Hz (NTSC)
- 1000Hz would be overkill and waste CPU cycles
- 250Hz is the sweet spot for retro emulation

### Section 3: Debug Options Removal (MEDIUM IMPACT)

```diff
# Remove kernel debug overhead
- CONFIG_DEBUG_INFO=y
+ # CONFIG_DEBUG_INFO is not set

- CONFIG_DEBUG_KERNEL=y
+ # CONFIG_DEBUG_KERNEL is not set

- CONFIG_DEBUG_VM=y
+ # CONFIG_DEBUG_VM is not set

- CONFIG_DEBUG_PREEMPT=y
+ # CONFIG_DEBUG_PREEMPT is not set

- CONFIG_DEBUG_MUTEXES=y
+ # CONFIG_DEBUG_MUTEXES is not set

- CONFIG_SCHED_DEBUG=y
+ # CONFIG_SCHED_DEBUG is not set

- CONFIG_SCHEDSTATS=y
+ # CONFIG_SCHEDSTATS is not set

- CONFIG_TIMER_STATS=y
+ # CONFIG_TIMER_STATS is not set

- CONFIG_PROFILING=y
+ # CONFIG_PROFILING is not set

- CONFIG_DYNAMIC_DEBUG=y
+ # CONFIG_DYNAMIC_DEBUG is not set

# Remove PM debug
- CONFIG_PM_DEBUG=y
- CONFIG_PM_ADVANCED_DEBUG=y
- CONFIG_PM_SLEEP_DEBUG=y
+ # CONFIG_PM_DEBUG is not set
+ # CONFIG_PM_ADVANCED_DEBUG is not set
+ # CONFIG_PM_SLEEP_DEBUG is not set

# Remove other debug
- CONFIG_KALLSYMS_ALL=y
+ # CONFIG_KALLSYMS_ALL is not set

- CONFIG_DEBUG_FS=y
+ # CONFIG_DEBUG_FS is not set
```

**Rationale**: Debug features add runtime overhead through additional checks, memory allocation, and code paths. For a production gaming device, these aren't needed.

### Section 4: CPU Frequency Governor (MEDIUM IMPACT)

```diff
# Current: Default to performance (always max frequency)
- CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y
- # CONFIG_CPU_FREQ_DEFAULT_GOV_SCHEDUTIL is not set

# Recommended: Default to schedutil (scheduler-driven DVFS)
+ # CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE is not set
+ CONFIG_CPU_FREQ_DEFAULT_GOV_SCHEDUTIL=y
```

**Rationale**: 
- Performance governor keeps CPU at max (1.512GHz) even when idle = wasted battery
- Schedutil governor is scheduler-aware, scales frequency based on actual load
- Emulators can still hit max frequency when needed
- Knulli's `system.cpu.governor=performance` setting can override this for gaming

**Alternative**: Keep `CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y` if you want max gaming performance out of the box and don't care about idle power. The userspace setting can switch governors anyway.

### Section 5: CMA/Memory (MEDIUM IMPACT)

```diff
# Current: 16MB CMA
- CONFIG_CMA_SIZE_MBYTES=16

# Recommended: 64MB CMA (matches your spec sheet)
+ CONFIG_CMA_SIZE_MBYTES=64
```

**Rationale**: Your device has 64MB CMA configured in device tree. The kernel default should match. More CMA helps Mali G31 with texture allocation.

### Section 6: I/O Scheduler (LOW-MEDIUM IMPACT)

```diff
# Current: CFQ default (designed for spinning disks)
- CONFIG_DEFAULT_CFQ=y
- CONFIG_DEFAULT_IOSCHED="cfq"

# Recommended: Deadline or NOOP for flash storage
+ # CONFIG_DEFAULT_CFQ is not set
+ CONFIG_DEFAULT_DEADLINE=y
+ CONFIG_DEFAULT_IOSCHED="deadline"
```

**Rationale**: CFQ is optimized for rotational drives. For SD cards/eMMC, deadline or noop provides lower latency.

---

## Buildroot defconfig Optimizations

In addition to the kernel config, update your `knulli-h700.board`:

```diff
# Current
- BR2_TARGET_OPTIMIZATION="-pipe -fsigned-char -mcpu=cortex-a53 -mtune=cortex-a53"

# Recommended
+ BR2_TARGET_OPTIMIZATION="-pipe -fsigned-char -mcpu=cortex-a53+crypto+crc -mtune=cortex-a53 -fomit-frame-pointer"
```

The `+crypto+crc` extensions enable hardware-accelerated AES and CRC32 instructions that your CPU supports (confirmed in your spec sheet).

---

## Risk Assessment

| Change | Risk Level | Reversibility |
|--------|-----------|---------------|
| HZ_250 | Low | Easy - just rebuild |
| -O2 optimization | Low | Easy - just rebuild |
| Remove debug | Low | Easy - just rebuild |
| Schedutil default | Very Low | Runtime changeable |
| CMA 64MB | Low | May need testing |
| Deadline I/O | Very Low | Runtime changeable |

---

## Expected Improvements

| Metric | Expected Change |
|--------|-----------------|
| Frame pacing | Better (4ms vs 10ms granularity) |
| CPU-bound emulation speed | +5-15% (from -O2) |
| Kernel boot time | Faster (smaller, no debug) |
| Kernel size | Smaller (~20-30% reduction) |
| Battery life (idle) | Better with schedutil |
| Battery life (gaming) | Same (performance governor used) |

---

## Implementation Steps

1. **Clone the Knulli distribution repo**
2. **Locate** `board/batocera/allwinner/h700/linux-sunxi64-legacy.config`
3. **Apply the kernel config changes** listed above
4. **Update** `configs/knulli-h700_defconfig` with the Buildroot changes
5. **Build** with `make knulli-h700_defconfig && make`
6. **Test** on device
7. **Benchmark** N64/Dreamcast games before/after

---

## Optional Aggressive Optimizations (Higher Risk)

If you want to push further (not recommended without testing):

```
# Disable kernel stack protector (saves cycles on every function call)
# CONFIG_CC_STACKPROTECTOR_STRONG is not set
CONFIG_CC_STACKPROTECTOR_NONE=y

# Disable KASLR (saves memory, faster boot)
# CONFIG_RANDOMIZE_BASE is not set
```

These reduce security. Only consider if this is a dedicated gaming device with no network exposure.
