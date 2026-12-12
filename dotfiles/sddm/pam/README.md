# SDDM-only authentication lockout

This policy is prepared for the observed Arch stack (`pam 1.7.3-1`, `pambase 20260616-1`, `sddm 0.21.0-7`). It is not active merely because these files exist in the repository. Installing it changes authentication and requires explicit approval.

## Policy and isolation

- Five consecutive failed authentications within 900 seconds lock a regular account out of SDDM password login for 900 seconds. A successful authentication before the threshold clears its SDDM failure history.
- `faillock-sddm.conf` uses `/var/lib/sddm-faillock`, separate from the existing global `/run/faillock` tally. The SDDM lock survives greeter restarts and reboot until its time expires. TTY and sudo keep their existing PAM policy and counters.
- `sddm-auth-local` preserves the observed authentication steps in `system-login` and `system-auth`, including shell/nologin checks, optional systemd-homed, module jumps, environment setup, and success reset. Only its three faillock calls select the separate policy.
- `sddm-auth.patch` changes only the auth include in `/etc/pam.d/sddm`. Existing keyring modules and account/password/session includes remain unchanged. Other PAM services, including `sddm-autologin`, are not edited; this does not enable autologin. The existing default root exemption is retained.
- This local auth stack must be reviewed against `/etc/pam.d/system-login` and `/etc/pam.d/system-auth` after `pambase` updates; isolating a service policy requires maintaining those auth steps explicitly.

The QML theme preserves PAM information messages after `loginFailed`. It cannot read an authoritative attempt count or unlock timestamp from the SDDM 0.21 theme API, so it does not invent a local lockout counter or countdown. PAM enforces the lock even if the greeter is reopened or the theme changes.

## Validation performed

The patch was dry-run against the observed SDDM PAM file. A comparison verified that the proposed authentication module order/control flags match the installed auth stack and that applying the patch to a temporary copy changes only the auth include.

A nonprivileged `pam_start_confdir` harness tested the installed real `pam_faillock` module with private configuration/tally files under `/tmp`. It used `pam_deny`/`pam_permit` credential fixtures, never a real password or the system's authentication service. The test verified eligibility after failures 1–4, reset on success, denial after the fifth failure including a succeeding credential fixture, isolation of a second tally, and expiry with a separate shortened one-second fixture policy. The production interval/unlock values are both 900; the test did not wait 15 minutes or test the live SDDM/PAM conversation.

To repeat the isolated policy checks from a normal-user terminal:

```bash
python tests/sddm/test_pam_policy.py
```

This compiles `tests/sddm/pam_probe.c` into a temporary directory using the installed C compiler and libpam. The test refuses to run as root. A restricted sandbox may return `PAM_SYSTEM_ERR`; run outside that sandbox as the normal user, without sudo.

## Installation status

On 2026-12-12, read-only inspection after user-side installation verified that the installed policy/auth include match the repository, the SDDM auth include points to `sddm-auth-local`, and the backup differs only by that include. Policy/include/backup permissions are root:root 0644 and the separate tally directory is root:root 0755. SDDM is still disabled/inactive; real SDDM/PAM authentication remains untested.

The agent's earlier noninteractive sudo attempt failed before making changes; the user then performed installation locally. Do not rerun these installation commands against the existing paths without review.

## Reviewed installation commands

Run from the repository root. First recheck the installed PAM files and ensure these new policy paths, `/var/lib/sddm-faillock`, and `/etc/pam.d/sddm.before-local-lockout` do not already exist. Stop and review if they do. Keep a logged-in TTY available with `Ctrl+Alt+F3` before testing real authentication.

```bash
sudo -n install -d -o root -g root -m 0755 /var/lib/sddm-faillock
sudo -n install -o root -g root -m 0644 dotfiles/sddm/pam/faillock-sddm.conf /etc/security/faillock-sddm.conf
sudo -n install -o root -g root -m 0644 dotfiles/sddm/pam/sddm-auth-local /etc/pam.d/sddm-auth-local
sudo -n patch --forward --backup --suffix=.before-local-lockout /etc/pam.d/sddm dotfiles/sddm/pam/sddm-auth.patch
```

The auth include is changed last, after its dependencies exist. `patch` checks the expected original line and creates the rollback copy. If passwordless sudo is unavailable, `-n` stops rather than asking the agent for a password; run the reviewed commands yourself in a trusted terminal after approval. No SDDM service restart, enablement, boot-target change, or reboot is part of this installation.

## Proposed TTY recovery — not executed

An SDDM-only lock does not add a TTY/sudo lock. Their preexisting policies still apply. From a working TTY or an already authenticated administrative terminal, inspect or clear only the SDDM tally:

```bash
sudo faillock --dir /var/lib/sddm-faillock --user archer
sudo faillock --dir /var/lib/sddm-faillock --user archer --reset
```

To restore the previous SDDM PAM routing:

```bash
sudo cp -a /etc/pam.d/sddm.before-local-lockout /etc/pam.d/sddm
```

After restoring that include, the separate files/tally are unused. Do not remove backups or failure records as part of routine rollback. Recovery commands also require explicit approval before the agent executes them.

Sources: [installed-version pam_faillock](https://man.archlinux.org/man/pam_faillock.8.en), [faillock policy options](https://man.archlinux.org/man/faillock.conf.5.en). The installed `faillock` usage was checked; recovery uses its supported `--dir` form.
