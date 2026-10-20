# Recovery & Rollback Guide: THELKA OS

> **Core Philosophy**: A failed operating system update must never stop a gamer from competing. If an update introduces a regression or boot issue, the system must recover to a verified functional state in under 60 seconds.

---

## 1. The Atomic A/B Deployment Model

THELKA OS utilizes `bootc` and OSTree to maintain dual deployments on the target machine:

```text
Physical NVMe Disk
┌──────────────────────────────────────────────────────────────┐
│ EFI System Partition (/boot/efi - FAT32)                     │
├──────────────────────────────────────────────────────────────┤
│ Boot Partition (/boot - ext4)                                │
├──────────────────────────────────────────────────────────────┤
│ Root Storage Pool (OSTree Store)                             │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ Deployment A (Staged New Image: thelka-os:v1.2.0)      │  │
│  │ [/usr mounted read-only, hash: sha256:abc123...]       │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ Deployment B (Current Known-Good: thelka-os:v1.1.9)    │  │
│  │ [/usr mounted read-only, hash: sha256:def456...]       │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                              │
├──────────────────────────────────────────────────────────────┤
│ State & User Data Partition (/var - Btrfs)                   │
│ (Persistent user home, game installations, caches)           │
└──────────────────────────────────────────────────────────────┘
```

When an update is delivered:
1. The new image is pulled and staged entirely in the background as a separate OSTree deployment.
2. The running deployment is untouched and remains 100% stable while games are running.
3. Upon system reboot, the bootloader directs the kernel to mount the new deployment.
4. The previous deployment remains intact on disk, immediately bootable at any time.

---

## 2. Rollback Procedures

### Scenario A: Rollback from Running Session
If the user experiences game instability or driver stutter following an update:
1. Open the THELKA OS Settings menu or terminal.
2. Execute the single rollback command:
   ```bash
   bootc rollback
   ```
3. Reboot the machine. The bootloader automatically boots into the previous deployment.

---

### Scenario B: Emergency Rollback from Bootloader Menu (No GUI / Black Screen)
If a display driver bug prevents the graphical session from starting:
1. Power on the PC.
2. Hold `Esc` or `Shift` to display the bootloader menu (GRUB2 / `systemd-boot`).
3. Select the secondary boot entry (labeled `THELKA OS (Rollback - Previous Deployment)`).
4. Press Enter. The machine boots directly into the known-good deployment.
5. To make this deployment permanent:
   ```bash
   bootc rollback
   ```

---

### Scenario C: Automated Boot Watchdog (Automatic Recovery)
THELKA OS integrates `systemd-boot-check-no-failures.service` and boot counting:
- When a new deployment boots, a hardware watchdog / timer begins (default: 60 seconds).
- The system must successfully reach `graphical.target` and start the Gamescope compositor.
- If the system kernel-panics, crashes, or hangs before completing the health check, the bootloader counter decrements.
- After 2 failed attempts, the bootloader **automatically falls back** to the previous deployment without requiring user intervention.

---

## 3. Disaster Recovery & Clean Reset

If user-space configuration in `/var` becomes corrupted:
- **Factory Reset User State**:
  - Boot into the recovery target via bootloader (`systemd.unit=rescue.target`).
  - Reset user configuration while preserving game data:
    ```bash
    # Reset desktop state
    rm -rf /var/home/*/.config
    ```
- **Preserved Game Libraries**: Steam libraries located on secondary drives or `/var/mnt/` are unaffected by system rollbacks or resets.
