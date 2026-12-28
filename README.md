# nim template

[![check](https://trev.zip/template/nim/actions/workflows/check.yaml/badge.svg?branch=main&logo=forgejo&logoColor=%23bac2de&label=check&labelColor=%23313244)](https://trev.zip/template/nim/actions?workflow=check.yaml)
[![vulnerable](https://trev.zip/template/nim/actions/workflows/vulnerable.yaml/badge.svg?branch=main&logo=forgejo&logoColor=%23bac2de&label=vulnerable&labelColor=%23313244)](https://trev.zip/template/nim/actions?workflow=vulnerable.yaml)
[![nixpkgs](https://nix-shield.trev.zip/?url=https://trev.zip/template/nim/raw/branch/main/flake.lock&input=nixpkgs&logoColor=%23bac2de&labelColor=%23313244&color=%235277C3)](https://nixos.org/)
[![nim](<https://shields.trev.zip/badge/dynamic/regex?url=https://trev.zip/template/nim/raw/branch/main/nim_template.nimble&search=requires%20%22nim%20%3E%3D%20(.*%3F)%22&replace=%241&logo=nim&logoColor=%23bac2de&label=version&labelColor=%23313244&color=%23FFE953>)](https://nim-lang.org/)

template for [nim](https://nim-lang.org/)

to initialize a new project, create a repository from this template and run:

```sh
./init.sh "Title" "Description"
```

or, in a new git repository with an `origin` remote, run:

```sh
nix flake init -t git+https://trev.zip/template/nim
bash init.sh "Title" "Description"
```

part of [trev.zip/template](https://trev.zip/template)

## using

### docker

```sh
docker run trev.zip/template/nim:latest
```

### nix

```sh
nix run git+https://trev.zip/template/nim.git
```

### download

https://trev.zip/template/nim/releases

## contributing

see [CONTRIBUTING.md](CONTRIBUTING.md) for requirements and getting started
