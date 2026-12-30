# Dave's Nix Config

Welcome to my nix configuration.  I have no idea how you ended up here but you
did.  Hit me up if you want to chat!  Enjoy the repo.

This repo is my workstations (`petrillo` and `zbornak`). The servers live in
[homelab](https://github.com/dlm/homelab), and app config (nvim, kitty, niri,
...) lives as plain dotfiles in [env](https://github.com/dlm/env), which this
repo links into place.

## Layout

- `hosts/` — one directory per machine, plus `common/` for what they share
  (`configuration.nix` for the system, `home.nix` for Home Manager).
- `modules/home/` — Home Manager modules, one per app or tool, each behind a
  `home.<name>.enable` option. Every file here is imported automatically.
- `modules/stacks/` — bigger system-level bundles, each behind
  `stacks.<name>.enable`. `desktop` is the shared base (login screen, file
  manager, ...) with each session under it (`stacks.desktop.i3`,
  `stacks.desktop.niri`, `stacks.desktop.cinnamon`); `backup` is restic to
  nuc-0.
- `modules/system/` — smaller system modules.
- `packages/` — local flakes for software I package myself (`haplab`,
  `wavebox`).

## Where a package goes

A feature gets first claim on its dependencies. Only what's left over goes in
a general list.

1. **A feature needs it.** It goes in that feature's module, next to the
   config that needs it. The neovim module installs nixd, nixfmt and gcc, the
   backup stack installs restic, and `launch` installs the apps env's launch
   script opens. key-safe's own module brings sops.
2. **It's a command-line tool I use outside of projects.** It goes in
   `modules/home/shell-tools.nix`.
3. **It's a windowed app nothing depends on.** It goes in
   `modules/home/desktop-apps.nix`.
4. **It only makes sense system-wide.** It goes in `environment.systemPackages`
   in `hosts/common/configuration.nix`, with a comment saying why. That list
   should stay short.

Project dev tools (go, gopls, linters, ...) don't go here at all. Each project
brings its own in its flake's devShell.

Prefer nixpkgs. Use a flatpak, through nix-flatpak's Home Manager module, only
when nixpkgs has no package or when the app refuses to run once it falls
behind upstream (Discord does).

Rebuild with:

```bash
sudo nixos-rebuild switch --flake .#<host>
```

# Notes

## Building against a local checkout of my own projects

Projects like `bivouac` and `muxwm` are pinned to GitHub in `flake.lock`. To
try local, uncommitted changes without pushing or touching the lock file,
override the input for a single rebuild:

```bash
sudo nixos-rebuild switch --flake .#petrillo \
    --override-input bivouac path:/home/dave/repos/dlm/bivouac
```

Once the changes are pushed, pick them up for real with
`nix flake update bivouac`.
