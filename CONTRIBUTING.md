# contributing

## requirements

- [nix](https://nixos.org/)

## getting started

```sh
nix develop
```

with [direnv](https://direnv.net/):

```sh
direnv allow
```

### dependencies

add a package with [nimble](https://github.com/nim-lang/nimble), which records it in `nim_template.nimble` and locks it in `nimble.lock`:

```sh
nimble add <name or url>
```

update the locked packages to the newest versions the requirements allow with:

```sh
nimble lock --refresh
```

`nix build` and `nix flake check` fetch each package in `nimble.lock` at its locked commit. renovate doesn't update nimble packages, and the `vulnerable` workflow doesn't check them, so update them and read their changelogs by hand

if a package needs a c library, add it to `buildInputs` in `flake.nix`

### run

```sh
nix run
```

with [nimble](https://github.com/nim-lang/nimble):

```sh
nimble run
```

### format

```sh
nix fmt
```

with [nph](https://github.com/arnetheduck/nph):

```sh
nph .
```

### check

```sh
nix flake check
```

with [nim](https://nim-lang.org/) and [nimble](https://github.com/nim-lang/nimble):

```sh
nph --check .
nim check --styleCheck:usages --styleCheck:error src/nim_template.nim
nimble test
```

### build

```sh
nix build
```

with [nimble](https://github.com/nim-lang/nimble):

```sh
nimble build
```

the program is built to `build/nim_template`

### release

with [bumper](https://trev.zip/llc/bumper):

```sh
bumper
```

releases are created automatically for [significant](https://www.conventionalcommits.org/en/v1.0.0/#summary) changes
