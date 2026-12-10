# Gentoo on proot-distro

Quick setup guide for running Gentoo (stage3) inside proot (on Termux) with a regular sudo user.

## 1. Install proot-distro and Gentoo

Run in your host shell (Termux):

```bash
apt update && apt upgrade -y
apt install proot-distro
proot-distro install gentoo/stage3:latest
```

## 2. Log in as root

```bash
proot-distro login stage3
```

## 3. Configure Portage for proot

Portage's sandboxes rely on namespaces that proot does not support, so disable them and enable binary packages to avoid compiling everything from source:

```bash
nano /etc/portage/make.conf
```

Add these lines:

```bash
FEATURES="-pid-sandbox -network-sandbox -ipc-sandbox -mount-sandbox -usersandbox getbinpkg"
EMERGE_DEFAULT_OPTS="--getbinpkg"
```

## 4. Sync the Portage tree and install tools

```bash
emerge-webrsync
emerge --ask=n app-admin/sudo app-editors/nano
```

## 5. Create a user

Replace `yourusername` with your own name:

```bash
useradd -m -g users -G wheel -s /bin/bash yourusername
```

## 6. Set a password

```bash
passwd yourusername
```

You will be prompted to enter and confirm the new password.

## 7. Give the user sudo access

```bash
EDITOR=nano visudo
```

Find and uncomment this line (remove the leading `#`):

```text
%wheel ALL=(ALL:ALL) ALL
```

## 8. Log in as your user

Exit the root session (`exit`), then from the host shell:

```bash
proot-distro login stage3 --user yourusername
```

Test sudo:

```bash
sudo whoami   # should print: root
```

## Notes

- Run `emerge --sync` (or `emerge-webrsync`) followed by `emerge -uDU @world` occasionally to keep the system up to date.
- If `emerge` fails with permission or namespace errors, double-check that all `-*-sandbox` flags are set in `FEATURES` inside `/etc/portage/make.conf`.
- If `sudo` throws a setuid or ownership error inside proot, launch the container with the isolated flag: `proot-distro login stage3 --isolated --user yourusername`
- This is the user dir you can access from host shell (Termux): `$PREFIX/var/lib/proot-distro/containers/stage3/rootfs/home/yourusername`
