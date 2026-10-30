# nixos-next

NixOS + home-manager configuration for two hosts:

| Host         | Role                                   | User module                      |
|--------------|----------------------------------------|----------------------------------|
| `vermillion` | Desktop/laptop (niri, noctalia, steam) | `swinchen-desktop`               |
| `carmine`    | Headless media server (jellyfin, *arr) | `swinchen` (CLI only)            |

```sh
sudo nixos-rebuild switch --flake .#vermillion
sudo nixos-rebuild switch --flake .#carmine
```

The rest of this file explains **how the config is wired together**: which
function calls which, and **which arguments are in scope at each layer**.

---

## TL;DR: four nested layers

Each layer is a separate run of the Nix **module system**, and each one has
its **own set of function arguments**. Most of the confusion comes from the
fact that `config`, `pkgs` and `lib` mean something different at every layer.

```
flake.nix  outputs = inputs: ...
│
└─ Layer 1: FLAKE-PARTS module          { self, inputs, config, lib, ... }:
   │  (every .nix file under modules/, collected by import-tree)
   │
   ├─ perSystem = { pkgs, system, self', inputs', ... }:      (Layer 1b)
   │     builds packages.<system>.wrappedHelix
   │
   └─ flake.nixosModules.<name> = ...
      flake.homeModules.<name>  = ...
      flake.nixosConfigurations.<host> = nixpkgs.lib.nixosSystem { modules = [...]; }
         │
         └─ Layer 2: NIXOS module               { config, pkgs, lib, options, modulesPath, ... }:
            │  (the values of flake.nixosModules.*)
            │
            └─ home-manager.users.swinchen = { imports = [ ... ]; }
               │
               └─ Layer 3: HOME-MANAGER module  { config, osConfig, pkgs, lib, ... }:
                     (the values of flake.homeModules.*)
```

Almost every file in `modules/` therefore looks like this:

```nix
{ self, inputs, ... }:          # <- Layer 1 (flake-parts) arguments
{
  flake.nixosModules.foo =
    { config, pkgs, lib, ... }: # <- Layer 2 (NixOS) arguments
    {
      # NixOS options here.
      # `self` and `inputs` are still usable here, through the closure
      # (see "The closure trick" below).
    };

  flake.homeModules.foo =
    { config, pkgs, lib, ... }: # <- Layer 3 (home-manager) arguments
    {
      # home-manager options here.
    };
}
```

**There are two function headers per file because there are two separate
module systems.** The outer one is called by flake-parts. The inner one is
*not called by anything yet*: it is stored as a value and called later by
`nixosSystem` (or by home-manager).

---

## Step by step

### 0. `flake.nix`: the entry point

```nix
outputs = inputs: inputs.flake-parts.lib.mkFlake
  { inherit inputs; }
  (inputs.import-tree ./modules);
```

- Nix calls `outputs` with `inputs`, an attrset of every flake input
  (`nixpkgs`, `home-manager`, `stylix`, ...) **plus `self`**, which is this
  flake's own final outputs, evaluated lazily.
- `inputs.import-tree ./modules` recursively finds every `*.nix` file under
  `modules/` and returns a module of the form `{ imports = [ ./modules/a.nix ./modules/b.nix ... ]; }`.
  - **Files or directories whose path contains `/_` are skipped.** That is
    why the hardware configs are called `_hardware-configuration.nix`: they
    are NixOS modules, not flake-parts modules, so import-tree must not load
    them as flake-parts modules. They are imported manually from inside a
    NixOS module instead (see `hosts/*/configuration.nix`).
  - File names and directory layout have **no meaning to Nix**. `common/`,
    `features/`, `hosts/` and `users/` are just for organization. All files
    end up as siblings in a single flat `imports` list.
- `flake-parts.lib.mkFlake { inherit inputs; } <module>` runs
  `lib.evalModules` with:
  - `specialArgs = { self = inputs.self; inputs; flake-parts-lib; moduleLocation; }`
  - `modules = [ <flake-parts built-in modules> <the import-tree module> ]`

  The `flake` option of the resulting config **is** the flake's output
  attrset (`nixosConfigurations`, `packages`, ...).

### 1. Layer 1: flake-parts modules (every file in `modules/`)

Every file is called as `{ self, inputs, config, lib, ... }: { ... }`.

| Argument           | What it is                                                                     |
|--------------------|--------------------------------------------------------------------------------|
| `inputs`           | All flake inputs (from `mkFlake { inherit inputs; }`)                          |
| `self`             | This flake's final outputs (`self.nixosModules.common`, `self.packages...`)    |
| `config`           | The **flake-parts** config: `config.flake.*`, `config.systems`, ...            |
| `lib`              | `nixpkgs.lib`                                                                  |
| `withSystem`, `getSystem`, `moduleWithSystem` | Helpers for reaching into `perSystem` values from outside it |
| `flake-parts-lib`  | flake-parts helper functions                                                   |

There is **no `pkgs` here**, because this layer is not tied to a CPU
architecture. For `pkgs`, use `perSystem` (layer 1b) or a NixOS/HM module.

The options these files set:

| Option                                | Defined by                                          | Used in                                          |
|---------------------------------------|-----------------------------------------------------|--------------------------------------------------|
| `systems`                             | flake-parts core                                    | `parts.nix` (`[ "x86_64-linux" ]`)               |
| `flake.nixosModules.<name>`           | flake-parts core                                    | `common/*`, `features/*`, `hosts/*`, `users/*`   |
| `flake.homeModules.<name>`            | `inputs.home-manager.flakeModules.home-manager`, imported in `parts.nix` | `features/*`, `users/*`    |
| `flake.nixosConfigurations.<host>`    | flake-parts core                                    | `hosts/*/default.nix`                            |
| `perSystem`                           | flake-parts core                                    | `features/helix.nix`                             |

Because these are module **options**, many files can each contribute a
different attribute and the module system merges them. For example
`features/gnupg.nix` defines `flake.nixosModules.gnupg` *and*
`flake.homeModules.gnupg`, and `users/swinchen/packages.nix` defines two
home modules in one file.

`self.nixosModules.foo` and `config.flake.nixosModules.foo` are the same
value. This repo uses `self.` throughout.

> Note: flake-parts wraps every `flake.nixosModules.<name>` value as
> `{ _class = "nixos"; _file = ...; imports = [ <your function> ]; }`.
> This does not change behaviour. It only gives better error messages and
> stops you from importing a NixOS module into home-manager by mistake.

#### 1b. `perSystem` (only `features/helix.nix`)

```nix
perSystem = { pkgs, system, self', inputs', config, lib, ... }: {
  packages.wrappedHelix = inputs.wrapper-modules.wrappers.helix.wrap { inherit pkgs; ... };
};
```

flake-parts calls this function once per entry in `systems` and moves the
result to `self.packages.<system>.wrappedHelix`.

| Argument  | What it is                                                                 |
|-----------|----------------------------------------------------------------------------|
| `pkgs`    | `inputs.nixpkgs.legacyPackages.${system}`, a **separate, default-config** nixpkgs |
| `system`  | `"x86_64-linux"`                                                           |
| `self'`   | `self` with `${system}` already selected (`self'.packages.wrappedHelix`)   |
| `inputs'` | Same for every input (`inputs'.agenix.packages.default`)                   |
| `config`  | The *perSystem* config (`config.packages.wrappedHelix`)                    |

You can build it directly with `nix build .#wrappedHelix`.

> Note: this `pkgs` is **not** the NixOS `pkgs`. It does not see
> `nixpkgs.config.allowUnfree = true` from `common/nix.nix`, or any overlays
> set in NixOS. That is fine for helix, but it will matter if you ever wrap
> an unfree package.

### 2. Building a host: `hosts/<host>/default.nix`

```nix
{ self, inputs, ... }: {
  flake.nixosConfigurations.vermillion = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.vermillionConfiguration
      self.nixosModules.common
      self.nixosModules.pipewire
      self.nixosModules.swinchen-desktop
      inputs.nix-index-database.nixosModules.nix-index
    ];
  };
}
```

`nixosSystem` is the **only function call in the repo that starts a new
evaluation**. It runs `lib.evalModules` again, this time with every
NixOS module from nixpkgs plus the list above. **No `specialArgs` are
passed**, so NixOS modules **do not** receive `self` or `inputs` as function
arguments (see the next section for how they still get them).

Everything a host gets is decided by this list, either directly or through
`imports` inside those modules.

### 3. Layer 2: NixOS modules (`flake.nixosModules.*` values)

These functions are called by `nixosSystem` as
`{ config, pkgs, lib, options, modulesPath, ... }: { ... }`.

| Argument      | What it is                                                                               |
|---------------|------------------------------------------------------------------------------------------|
| `config`      | The **whole NixOS system config** for this host (`config.networking.hostName`, `config.age.secrets.sabnzbd.path`, `config.programs.niri.package`, ...) |
| `pkgs`        | nixpkgs for this host, built from `inputs.nixpkgs` using `nixpkgs.hostPlatform` (set in `_hardware-configuration.nix`) and `nixpkgs.config` (`allowUnfree`, set in `common/nix.nix`) |
| `lib`         | `nixpkgs.lib`                                                                            |
| `options`     | All declared NixOS options                                                               |
| `modulesPath` | Path to `nixos/modules` in nixpkgs (used by the hardware config)                         |
| `utils`       | NixOS internal helpers                                                                   |

**Not available as arguments:** `self`, `inputs`. See below.

#### The closure trick (why `inputs` works inside NixOS modules)

```nix
# modules/common/default.nix
{ self, inputs, ... }: {                              # Layer 1 binds self & inputs
  flake.nixosModules.common = { pkgs, ... }: {        # Layer 2 function, defined *inside* Layer 1
    imports = [ self.nixosModules.boot inputs.stylix.nixosModules.stylix ... ];
    environment.systemPackages = [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
```

The inner function is written *inside* the outer one, so it can see the
outer function's variables (`self` and `inputs`) by normal lexical scoping.
NixOS never passes them; the function already captured them when it was
created. That is why:

- `modules/hosts/vermillion/configuration.nix` takes `{ inputs, ... }` on
  the **outer** function to use `inputs.noctalia` inside the inner one.
- `modules/features/helix.nix` uses `self.packages.${...}.wrappedHelix`
  inside its NixOS module.

**Rule of thumb:** if you need `self` or `inputs` in a NixOS or HM module,
add them to the **outer** (flake-parts) argument list, not the inner one.
If you put `{ inputs, pkgs, ... }:` on the inner function, evaluation fails
with `attribute 'inputs' missing`.

(The other common approach is `nixosSystem { specialArgs = { inherit inputs; }; }`.
This repo does not do that. Because of the closure trick it does not need to.)

#### What each NixOS module pulls in

```
nixosConfigurations.vermillion  (nixosSystem modules = [...])
├── vermillionConfiguration        hosts/vermillion/configuration.nix
│   └── imports ./_hardware-configuration.nix
├── common                         common/default.nix
│   ├── boot, locale, nix-settings, fonts, networking, openssh, no-sleep
│   ├── inputs.stylix.nixosModules.stylix
│   ├── inputs.agenix.nixosModules.default          -> provides age.secrets.*
│   ├── inputs.home-manager.nixosModules.home-manager -> provides home-manager.*
│   └── sets home-manager.{useGlobalPkgs,useUserPackages,backupFileExtension,sharedModules}
├── pipewire                       common/pipewire.nix
├── swinchen-desktop               users/swinchen/desktop.nix
│   ├── imports swinchen           users/swinchen/default.nix
│   │   ├── imports helix, fish, gnupg, zellij   (the NixOS halves in features/)
│   │   ├── users.users.swinchen, openssh AllowUsers, nix trusted-users
│   │   └── home-manager.users.swinchen.imports = [ starship fish git gnupg
│   │                                               swinchen-home swinchen-fish swinchen-git
│   │                                               swinchen-zellij swinchen-packages ]
│   └── home-manager.users.swinchen.imports = [ alacritty ghostty
│                                               swinchen-stylix swinchen-desktop-packages ]
└── inputs.nix-index-database.nixosModules.nix-index

nixosConfigurations.carmine
├── carmineConfiguration           hosts/carmine/configuration.nix (+ _hardware-configuration.nix)
├── common                         (same as above)
└── swinchen                       (CLI only: no terminals, GUI apps, or stylix)
```

`swinchen-desktop` sets `home-manager.users.swinchen.imports` and so does
`swinchen`. The two lists **merge**; one does not replace the other. The
same happens with `users.users.swinchen.extraGroups` (from
`users/swinchen/default.nix` plus `"podman"` from vermillion's config) and
`environment.systemPackages` (from `common`, `helix`, `zellij` and the host).

### 4. Layer 3: home-manager modules (`flake.homeModules.*` values)

The home-manager NixOS module (imported by `common`) declares the option
`home-manager.users.<name>`. Each value is itself a module (a "submodule").
Home-manager runs **another** `evalModules` per user, with:

- the modules you list in `home-manager.users.swinchen` (the `imports` above,
  plus `home.username` and `home.homeDirectory`),
- `home-manager.sharedModules` from `common` (stylix's HM module and
  `stylix.overlays.enable = false`), added for **every** user,
- all of home-manager's built-in modules (`programs.git`, `programs.fish`, ...).

The functions are called as `{ config, osConfig, pkgs, lib, ... }: { ... }`.

| Argument      | What it is                                                                         |
|---------------|------------------------------------------------------------------------------------|
| `config`      | **This user's home-manager config** (`config.programs.starship.package`, `config.home.homeDirectory`). Not the NixOS config. |
| `osConfig`    | The NixOS `config` of the host this user is on (e.g. `osConfig.networking.hostName`) |
| `pkgs`        | **The same `pkgs` as NixOS**, because `home-manager.useGlobalPkgs = true`          |
| `lib`         | `nixpkgs.lib` extended with `lib.hm.*` helpers                                     |
| `name`        | The user name (`"swinchen"`)                                                       |
| `osClass`     | `"nixos"`                                                                          |
| `modulesPath` | home-manager's `modules/` directory                                                |
| *(any `home-manager.extraSpecialArgs`)* | none are set in this repo                                |

`self` and `inputs` are again **not** arguments; use the closure trick.

`useUserPackages = true` means `home.packages` are installed through
`users.users.swinchen.packages` (into `/etc/profiles/per-user/swinchen`)
instead of `~/.nix-profile`.

---

## Worked example: where does `GPG_TTY` come from?

1. `flake.nix` → `mkFlake` → import-tree loads `modules/features/gnupg.nix`
   as a **flake-parts module**.
2. That file sets two flake-parts options, `flake.nixosModules.gnupg` and
   `flake.homeModules.gnupg`. Both values are uncalled functions.
3. `modules/hosts/vermillion/default.nix` calls `nixosSystem` with
   `self.nixosModules.swinchen-desktop` → which imports
   `self.nixosModules.swinchen` → which imports `self.nixosModules.gnupg`.
   **NixOS** now calls the gnupg NixOS function with `{ pkgs, ... }`, which
   enables `programs.gnupg.agent` with `pkgs.pinentry-curses`.
4. The same `swinchen` module sets
   `home-manager.users.swinchen.imports = [ ... self.homeModules.gnupg ... ]`.
5. **Home-manager** evaluates the user's modules and calls the gnupg HM
   function, which appends `set -gx GPG_TTY (tty)` to
   `programs.fish.interactiveShellInit`.
6. `swinchen-fish` also sets `programs.fish.interactiveShellInit`. Those
   strings are **concatenated**, and home-manager writes them to
   `~/.config/fish/config.fish`.

Same idea for starship: `features/starship.nix` reads
`config.programs.starship.package`. That `config` is the **home-manager**
config, because it is a `homeModules` function.

---

## Cheat sheet: "can I use X here?"

| I'm writing...                                    | `self`/`inputs` | `pkgs`                 | `config` means                 | NixOS config from HM |
|---------------------------------------------------|-----------------|------------------------|--------------------------------|----------------------|
| Top of a file in `modules/` (flake-parts)         | ✅ argument      | ❌                      | flake-parts config (`config.flake.*`) | –           |
| `perSystem = { ... }:`                            | ✅ via closure (`self'`, `inputs'` as args) | ✅ default nixpkgs | perSystem config  | –                  |
| `flake.nixosModules.x = { ... }:`                 | ✅ via closure only | ✅ host's pkgs       | NixOS system config            | –                    |
| `flake.homeModules.x = { ... }:`                  | ✅ via closure only | ✅ host's pkgs (useGlobalPkgs) | this user's HM config | `osConfig`          |
| `_hardware-configuration.nix` (plain NixOS module)| ❌ (no outer function) | ✅                | NixOS system config            | –                    |

## Conventions in this repo

- `modules/common/`: NixOS modules every host gets, all bundled by
  `nixosModules.common`. `pipewire` lives here too, but it is **not** in
  `common` and is opted into per host.
- `modules/features/`: neutral, reusable feature modules. A feature may have
  a NixOS half (`nixosModules.X`), a home-manager half (`homeModules.X`), or
  both, all with the same name.
- `modules/users/<name>/`: one user's account (NixOS) and personal
  preferences (`homeModules.<name>-*`), layered on top of the features.
  `default.nix` is the CLI-level bundle; `desktop.nix` adds GUI pieces.
- `modules/hosts/<host>/`: `default.nix` calls `nixosSystem`;
  `configuration.nix` holds host-specific settings as
  `nixosModules.<host>Configuration`; `_hardware-configuration.nix` is the
  generated hardware config (hidden from import-tree by the `_`).
- `secrets/`: agenix. `secrets.nix` lists the public keys for each `.age` file
  (used by the `agenix` CLI only, not imported by the flake). Secrets are
  declared with `age.secrets.<name>` in NixOS (see carmine's sabnzbd).

## Recipes

**Add a feature:** create `modules/features/foo.nix`:

```nix
{ ... }: {
  flake.nixosModules.foo = { pkgs, ... }: { environment.systemPackages = [ pkgs.foo ]; };
  flake.homeModules.foo  = { ... }:       { programs.foo.enable = true; };
}
```

Then add `foo` to the `imports` in `users/swinchen/default.nix` (NixOS half)
and/or to `home-manager.users.swinchen.imports` (HM half). No registration
is needed, because import-tree finds the file automatically. **The file must
be tracked by git (`git add`)**, or the flake will not see it.

**Add a host:** create `modules/hosts/newhost/{default.nix,configuration.nix,_hardware-configuration.nix}`,
copying the pattern from `carmine`.

**Use a flake input inside a module:** add `inputs` to the outer argument set:

```nix
{ inputs, ... }: {
  flake.nixosModules.bar = { pkgs, ... }: {
    environment.systemPackages = [ inputs.bar.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
```

## Inspecting things from the REPL

```sh
nix repl
nix-repl> :lf .
nix-repl> nixosModules                                  # all exported NixOS modules
nix-repl> homeModules                                   # all exported HM modules
nix-repl> nixosConfigurations.vermillion.config.networking.hostName
nix-repl> nixosConfigurations.vermillion.config.home-manager.users.swinchen.programs.git.settings
nix-repl> nixosConfigurations.vermillion.config.home-manager.users.swinchen.home.packages
nix-repl> packages.x86_64-linux.wrappedHelix
```
