[![Docker Image Version](https://img.shields.io/docker/v/matteopic/therion)](https://hub.docker.com/r/matteopic/therion)
[![GitHub marketplace](https://img.shields.io/badge/marketplace-compile--with--therion-blue?logo=github&style=flat-square)](https://github.com/marketplace/actions/compile-with-therion)

Therion Container
=================

This is the docker container version for [therion](https://github.com/therion/therion) project.

Init submodules
---------------
After you have cloned this repository you need to launch following commands

  git submodule --init
  git submodule update

Run with Docker
---------------

The container build is available on [Docker Hub](https://hub.docker.com/repository/docker/matteopic/therion).
To use it, just mount your project dir in any container path (the example below uses `/opt`) and pass the `.thconfig` file as usual.

	docker run --rm -it -v "C:\mytherionproject:/opt" --workdir /opt matteopic/therion:6.3.4 project.thconfig

Forgejo container registry
--------------------------

Woodpecker CI (`.woodpecker.yml`) builds every push to `main`, every tag and manual runs, and publishes
`forge.scoutdev.org/orson/therion` tagged with the Therion version (read from `therion/CHANGES`), `latest`
and the commit hash.

	docker run --rm -it -v "$PWD:/opt" --workdir /opt forge.scoutdev.org/orson/therion:6.4.1 project.thconfig

An Alpine Linux variant (smaller, musl libc, ImageMagick 7, no Survex tools) is built from `Dockerfile.alpine`
and tagged `<version>-alpine`, `alpine` and `<commit>-alpine`:

	docker run --rm -it -v "$PWD:/opt" --workdir /opt forge.scoutdev.org/orson/therion:6.4.1-alpine project.thconfig

In a Woodpecker step:

```yaml
steps:
  - name: build
    image: forge.scoutdev.org/orson/therion:6.4.1
    commands:
      - therion project.thconfig
```

GitHub Action
-------------

You can use the action to let the github compile and release the project for you.

## Example usage

Use following step snippet for the `.github/workflows/main.yml` file.

```yaml
jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - name: Build with therion
        uses: matteopic/therion-container@6.3.4
        with:
          thconfig: 'myproject.thconfig'
```

## Customizing

### inputs

The following inputs can be used as `step.with` keys:

| Name                         | Type     | Default            |Description                                                                                                  |
|------------------------------|----------|--------------------|-------------------------------------------------------------------------------------------------------------|
| `thconfig`                   | String   |                    | Therion config file used for the build. Path is relative to repository root. (Required)                     |

**Required** The path of thconfig file relative to the repository.

For a full working example look at [grotta del fiume](https://matteopic.github.io/grotta-del-fiume/) project.
When a push occurs therion project is compiled and resulting PDF, LOX files are published in a github hosted website.
[Here the github workflow](https://github.com/matteopic/grotta-del-fiume/blob/master/.github/workflows/build-site.yml)
