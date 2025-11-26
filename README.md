# Portable Environments via Ansible

This repository now uses **Ansible** to orchestrate both shell-only development
workspaces and portable Ubuntu Desktop virtual machines. Everything is still
wrapped behind `just` so that day-to-day automation stays familiar.

```
just install               # host prerequisites (Ansible, Parallels CLI, etc.)
just develop <project>     # provision a shell-only workspace
just desktop build         # build/refresh the global Ubuntu Desktop ISO
just desktop update        # push config to every registered desktop VM
just desktop create <name> # spin up a Parallels VM with the latest build
just desktop start <name>  # open an existing Parallels VM
just desktop doctor        # quick host-health check for the desktop workflow
```

The long-term goal is to have repeatable commands that hydrate the same set of
dotfiles, CLI tooling, and desktop experiences across projects.

---

## 1. Prerequisites (`just install`)

The install command validates Homebrew and ensures:

- `ansible`, `ansible-lint`, `rsync`, `xorriso`
- `jq` (for manipulating manifests/registries)
- A Parallels Desktop CLI check (`prlctl`) so we know virtualization tooling is available

You can run the steps manually if you prefer, but the script will upgrade or
install the pieces automatically and warn if Parallels Desktop CLI tools are missing (install Parallels and enable **Preferences → Advanced → Install command line tools**).

```
just install
```

After the run, you should see an `ansible --version` summary.

---

## 2. Development Shells (`just develop <project>`)

The `develop` recipe calls `ansible/playbooks/develop.yml`, which currently:

1. Creates `~/Development/<project>` (or `${DEV_WORKSPACE_DIR}` if set).
2. Copies the shared dotfiles (from `legacy/dotfiles`) into `.dotfiles/`.
3. Drops a provisioning marker so you know when Ansible last touched the folder.

Usage:

```
just develop podstock
```

This sets the groundwork for future tasks (installing language runtimes,
bootstrapping project dependencies, etc.)—extend `ansible/roles/develop` as
needed.

---

## 3. Desktop Workflow (`just desktop ...`)

The desktop workflow is now split across four subcommands:

- `just desktop build`  
  Runs `ansible/playbooks/desktop.yml` to refresh the global ISO artefacts in `dist/desktop/`.  
  Outputs:
  - Base Ubuntu Desktop ISO (`ubuntu-24.04.3-desktop-arm64.iso`)
  - Autoinstall ISO (`ubuntu-24.04.3-desktop-arm64-autoinstall.iso`)
  - Versioned copies under `dist/desktop/releases/<build_id>/`
  - `dist/desktop/manifest.json` (metadata, build id, checksum, authorized keys)
  - Shared dotfiles cached alongside the ISO

- `just desktop create <name>`  
  Uses the latest autoinstall image to create a Parallels VM (`desktop-<name>`) with:
  - Shared networking (Parallels “Shared” mode) so the guest is reachable at `10.211.55.x`
  - Baseline snapshot (`baseline-<build_id>`)
  - Registry entry in `dist/desktop/vms.json` tracking bundle path, guest IP, last update, snapshots
  - Automatic wait for autoinstall/cloud-init completion before detaching the ISO

- `just desktop start <name>`  
  Starts and opens a previously registered VM (`desktop-<name>`) and prints the direct
  SSH endpoint (`ssh tyler@10.211.55.x`). If the IP hasn’t been captured yet it falls
  back to the forwarded host port.

- `just desktop update`  
  Reads `dist/desktop/vms.json`, starts each VM if necessary, snapshots it, and runs
  `ansible/playbooks/desktop-update.yml` against the guest IP (`10.211.55.x:22`). After
  a successful run it stamps `last_update`/`last_snapshot` back into the registry.

There’s also `just desktop doctor`, which verifies host prerequisites (`ansible-playbook`, `prlctl`, `xorriso`, SSH keys, manifest/registry presence) and points out anything missing.

### Host-side Retina Requirements

The guest tweaks assume the hypervisor exposes a HiDPI-capable display. Before running
`just desktop create` ensure the VM template is configured with:

- **Parallels Desktop**: Display set to **Best for Retina**, 3D acceleration on, Shared
  networking. For other hypervisors pick the equivalent “HiDPI/Retina” preset.
- Recommended guest resolution: **2560×1600 @ 200%** (adjust as needed once booted).
- Minimum resources: **4 vCPUs**, **8–12 GB RAM**, NVMe-backed virtual disk if available.

Without these host-level knobs the in-guest changes below can’t fully eliminate blurry
text.
### Autoinstall defaults

The autoinstall build runs automatically and creates a `tyler` user with the
password `tyler`. It also:

- Installs Docker Engine (`docker.io`), VS Code (`.deb`), Alacritty, jq, GNOME Tweaks,
  Mesa Vulkan drivers, `fonts-firacode`, `fonts-dejavu`, `fonts-liberation`, and other desktop niceties tuned for Apple
  Silicon desktops.
- Downloads Cursor (Linux arm64 `.deb`) and the GitHub Desktop Linux fork from
  [shiftkey/desktop](https://github.com/shiftkey/desktop) automatically.
- Installs 1Password using the official Linux distribution so the desktop can share vaults out of the box.
- Copies dotfiles from `legacy/dotfiles/` into the new user’s home directory.
- Syncs your host SSH keypair (if `~/.ssh/id_*` exists) into `~/.ssh` with correct
  permissions so outbound Git/SSH just works.
- Applies HiDPI defaults: fractional scaling, GNOME text scaling, Alacritty font sizing,
  and `GDK_SCALE=2` to produce a crisp Retina-like experience out of the box.

You can tweak these behaviours in `ansible/roles/desktop/defaults/main.yml`:

```yaml
desktop_autoinstall_enabled: true
desktop_autoinstall_username: "tyler"
desktop_autoinstall_password: "tyler"
desktop_autoinstall_packages:
  - openssh-server
  - docker.io
  - curl
  - rsync
  - alacritty
  - jq
  - gnome-tweaks
  - mesa-utils
  - mesa-vulkan-drivers
  - fonts-firacode
  - fonts-dejavu
  - fonts-liberation
desktop_autoinstall_vscode_deb_url: "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-arm64"
desktop_autoinstall_cursor_deb_url: ""  # overrides default Cursor URL if needed
desktop_authorized_keys:
  - "ssh-ed25519 AAAA..."
desktop_retina_scaling: 200
desktop_retina_text_scaling: 1.1
desktop_retina_font_antialiasing: "rgba"
desktop_retina_font_hinting: "slight"
desktop_retina_wayland: true
desktop_retina_enable_trim: true
```

During autoinstall the script writes to `/var/log/autoinstall-postinstall.log` inside
the VM so you can audit what ran. The `dist/desktop/ansible-desktop.log` file
records each build, and `dist/desktop/vms.json` tracks every created VM (name,
bundle path, SSH port, last update, last snapshot).

---

## 4. Repository Layout

```
ansible/
  ansible.cfg            # default inventory + callback settings
  group_vars/            # shared variables
  inventory/             # localhost inventory (expand as needed)
  playbooks/             # desktop.yml, desktop-update.yml, develop.yml
  roles/
    desktop/             # builds ISO + autoinstall + manifest
    desktop_retina/      # HiDPI, font, performance tuning inside the guest
    desktop_update/      # day-two config managed via SSH / Ansible
    develop/             # hydrates shell-only workspaces
legacy/                  # original container-based reference (unchanged)
scripts/
  install.sh             # Homebrew dependencies
  develop.sh             # ansible-playbook wrapper for develop.yml
  desktop-build.sh       # wrapper for desktop.yml
  desktop-create.sh      # Parallels VM creation helper
  desktop-start.sh       # opens existing Parallels VM
  desktop-update.sh      # pushes updates to all VMs
  desktop-doctor.sh      # host diagnostics
Justfile                 # user-facing automation
```

Adjust `ansible/group_vars/all.yml` or role defaults to point at different
dotfiles, releases, or output folders.

---

## 5. Extending the Roles

- **Desktop role** (`ansible/roles/desktop/`): add tasks to customise the ISO,
  generate UTM bundles, or post-process the image. A natural next step is to
  wrap `virt-customize` or cloud-init scripts so the desktop is ready to use
  immediately.

- **Develop role** (`ansible/roles/develop/`): install tooling, language
  runtimes, editors, etc. per project. Extra vars can be passed via
  `just develop <project> -- --tags python` and handled inside the playbook.

---

## 6. Smoke Test

After running `just install`, try:

```
just develop sample
just desktop build
just desktop create sample
just desktop start sample
just desktop update
```

You should see a new `~/Development/sample/` folder plus:

- `dist/desktop/` containing the ISO artefacts + manifest
- `dist/desktop/vms.json` with an entry for `sample`
- A `desktop-sample` Parallels VM with SSH access (`ssh -p <port> tyler@127.0.0.1`)

These commands confirm the new Ansible + Parallels pipeline is wired correctly.

---

Questions, ideas, or additional automation needs—drop them into the repo and we
can extend the playbooks or roles as required.

