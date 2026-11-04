# Recovery & Rollback Guide: Arena OS

> **Core Philosophy**: A failed operating system update must never stop a gamer from competing. If an update introduces a regression or boot issue, the system must recover to a verified functional state in under 60 seconds.

---

## 1. The Atomic A/B Deployment Model

Arena OS utilizes `bootc` and OSTree to maintain dual deployments on the target machine:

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
│  │ Deployment A (Staged New Image: arena-os:v1.2.0)       │  │
│  │ [/usr mounted read-only, hash: sha256:abc123...]       │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ Deployment B (Current Known-Good: arena-os:v1.1.9)     │  │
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
1. Open the Arena OS Settings menu or terminal.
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
3. Select the secondary boot entry (labeled `Arena OS (Rollback - Previous Deployment)`).
4. Press Enter. The machine boots directly into the known-good deployment.
5. To make this deployment permanent:
   ```bash
   bootc rollback
   ```

---

### Scenario C: Automated Boot Watchdog (Proposed Design — Unverified)

> [!NOTE]
> **Status**: Design proposal under active development for Milestone 1. Must be verified in
> QEMU/KVM test environments (`tests/integration/vm-boot-test.sh`) before marking complete.

Arena OS plans to integrate `systemd-boot-check-no-failures.service` with bootloader boot counting:
- When a new deployment boots, a watchdog timer starts (target: 60 seconds).
- The system must successfully reach the target milestone (`graphical.target` in production).
- If a kernel panic, crash, or freeze occurs before completing the check, the bootloader counter decrements.
- After 2 failed attempts, the bootloader automatically falls back to the previous deployment.

---

## 3. Disaster Recovery & Clean Reset

If user-space configuration in `/var` becomes corrupted:

> [!CAUTION]
> **Human Action Required — Not Automatable**  
> Factory-resetting user state involves removing files from `/var/home/`. No script,
> agent, or daemon in this repository should execute this operation automatically.
> It must be performed manually by a logged-in user or system administrator, after
> explicit confirmation that the data can be discarded.

**Design Intent (Unverified — to be demonstrated in VM before M1 completion):**
1. Boot into the rescue target via bootloader (`systemd.unit=rescue.target`).
2. Identify configuration directories to remove — for example,
   `/var/home/<username>/.config/` for desktop state.
3. Remove only the targeted directories after verifying their contents are recoverable.
4. Game libraries stored on separate volumes or under `/var/mnt/` are unaffected by
   OS-level rollbacks.

> [!WARNING]
> Any concrete shell commands that operate on `/var/home/` will be added to this guide
> **only after** they have been tested in an isolated VM and the test evidence has been
> recorded in `project-state/CURRENT_STATE.md`. Do not derive shell one-liners from this
> document until that verification step is complete.

