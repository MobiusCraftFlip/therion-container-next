Therion Container
=================

> This is a fork of [matteopic/therion-container](https://github.com/matteopic/therion-container).
> It adds an Alpine variant, tests every image against Therion's sample projects, and publishes to the
> GitHub Container Registry.

Container images for [Therion](https://github.com/therion/therion), the cave survey processing and
mapping tool, built by GitHub Actions and published to `ghcr.io/mobiuscraftflip/therion`.

The image's entrypoint is `therion`, and it includes everything Therion needs to produce maps and
models: TeX Live (pdfTeX and MetaPost), PROJ, ImageMagick and Ghostscript.

Images
------

| Tag                                         | Base             | Notes                                |
|---------------------------------------------|------------------|--------------------------------------|
| `6.4.1`, `latest`, `<commit>`               | Ubuntu 26.04 LTS | Includes the Survex tools            |
| `6.4.1-alpine`, `alpine`, `<commit>-alpine` | Alpine 3.25      | Smaller; musl libc, no Survex tools¹ |

¹ Alpine's packaged MetaPost can't typeset labels, so the Alpine image uses TeX Live's own `mpost`
build (verified against TeX Live's package database) instead.

The version tag follows the Therion release in the `therion` submodule. `<commit>` is the full hash of
the commit in this repository that the image was built from.

### Ubuntu or Alpine?

Both images run Therion at the same speed: the differences below are within run-to-run noise. Choose
Alpine for a smaller download, or Ubuntu if you need the Survex tools (`cavern`, `aven`, …) or want to
run JavaScript actions inside the container in GitHub Actions.

|                                              | Ubuntu (`6.4.1`) | Alpine (`6.4.1-alpine`) |
|----------------------------------------------|-----------------:|------------------------:|
| Download (compressed)                        |           248 MB |                  107 MB |
| Size on disk                                 |           944 MB |                  431 MB |
| Start up (`therion --version`)               |           0.78 s |                  0.74 s |
| Small survey ([DPS][dps], 1 cave, 55 stations) |         1.05 s |                  1.01 s |
| Large survey ([Dan yr Ogof][dyo], full plan and 3D model) | 5.45 s |            5.87 s |
| All 43 Therion sample projects               |          10.66 s |                  9.87 s |

Times are the median wall-clock time of a whole `docker run`, including starting the container: 10 runs
each (5 for the samples), alternating between the images. Measured on 2026-12-07 on an Intel Core
i7-14700 with Docker 29. Dan yr Ogof was built from
[`DYO/dyo-thconfig.thconfig`](https://github.com/CaveSurveying/gb.south-wales.dan-yr-ogof/blob/main/DYO/dyo-thconfig.thconfig)
at commit `69082e7`, with PROJ's OSTN15 grid already downloaded; on a fresh container, the first
build of a project using `cs osgb:*` also downloads the grid.

[dps]: https://github.com/MobiusCraftFlip/DPS-and-surrounding-caves
[dyo]: https://github.com/CaveSurveying/gb.south-wales.dan-yr-ogof

Run with Docker
---------------

Mount your project directory anywhere in the container (`/opt` below) and pass the `.thconfig` file as
you would to `therion`:

	docker run --rm -v "$PWD:/opt" --workdir /opt ghcr.io/mobiuscraftflip/therion:6.4.1 project.thconfig

PROJ downloads transformation grids (for example for `cs osgb:*`) from https://cdn.proj.org on first
use, so the container needs network access for projects that use them.

GitHub Action
-------------

This repository is also a GitHub Action, **Build with Therion** ([`action.yml`](action.yml)), that runs
Therion on a project with the Ubuntu image. Each release is named after the Therion version it runs:

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - name: Build with Therion
        uses: MobiusCraftFlip/therion-container-next@6.4.1
        with:
          thconfig: project.thconfig
          working-directory: survey      # optional, defaults to the repository root
```

| Input               | Required | Default | Description                                                  |
|---------------------|----------|---------|--------------------------------------------------------------|
| `thconfig`          | yes      |         | Path of the `.thconfig` file, relative to `working-directory` |
| `working-directory` | no       | `.`     | Directory to run Therion in, relative to the repository root |

Therion's output files are written to the workspace, so later steps can upload or publish them.

For a complete example, see
[MobiusCraftFlip/DPS-and-surrounding-caves](https://github.com/MobiusCraftFlip/DPS-and-surrounding-caves):
its [workflow](https://github.com/MobiusCraftFlip/DPS-and-surrounding-caves/blob/main/.github/workflows/survey.yml)
draws the survey with this action, processes a Survex file with `cavern` from the same image, and
publishes the results as a release on every push to `main`.

Use the container in GitHub Actions
-----------------------------------

For more control, run the job in the container and call `therion` from `run` steps. A workflow that
builds a survey on every push to `main` and on manual runs, and keeps the results as an artifact:

```yaml
name: Survey

on:
  push:
    branches: [main]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    container: ghcr.io/mobiuscraftflip/therion:6.4.1   # or 6.4.1-alpine
    steps:
      - uses: actions/checkout@v7
      - run: therion --version
      - run: therion project.thconfig
        working-directory: survey        # directory containing the .thconfig
      - uses: actions/upload-artifact@v4
        with:
          name: survey
          path: |
            survey/*.pdf
            survey/*.3d
```

`actions/checkout` and `actions/upload-artifact` run on the Ubuntu image. On the Alpine image,
JavaScript actions can't run inside the container (they need glibc), so use plain `run` steps there,
or run `docker run` from a normal job as in [Run with Docker](#run-with-docker).

Building
--------

Therion is a git submodule, so clone with it:

	git clone --recurse-submodules https://github.com/MobiusCraftFlip/therion-container-next.git

or, in an existing clone:

	git submodule update --init

Then build either image:

	docker build -t therion .
	docker build -f Dockerfile.alpine -t therion:alpine .

`compose.yml` builds the Ubuntu image and runs `check-image.sh`, which compiles every sample project
from the submodule:

	docker compose run --rm therion

CI
--

[`.github/workflows/build.yml`](.github/workflows/build.yml) builds the Ubuntu and Alpine images in
parallel and runs `check-image.sh` in each: it compiles every project in Therion's `samples` directory
and fails if any of them fails. On pushes to `main` and tags, and manual runs on them, it then pushes the images
with the tags above. Pull requests and other branches are built and tested but not published.

[`.github/workflows/therion-release.yml`](.github/workflows/therion-release.yml) checks daily for a
new Therion release. When there is one, it opens a pull request that moves the submodule to it and
updates the version in this README, `action.yml` and `CHANGELOG.md`, then runs the build on that branch
so the test results show up as checks on the pull request. It needs **Allow GitHub Actions to create and
approve pull requests** enabled under **Settings › Actions › General**, and can also be run by hand from
the Actions tab.

Dependabot ([`.github/dependabot.yml`](.github/dependabot.yml)) opens pull requests for new versions of
the actions used by the workflows and of the Alpine base image; these are built and tested the same way.

[`.github/workflows/release.yml`](.github/workflows/release.yml) releases the action: when the build
passes on `main` with a Therion version that has no release yet, it tags the commit `X.Y.Z` and creates
a GitHub release from that version's `CHANGELOG.md` entry.

The build publishes with the workflow's own `GITHUB_TOKEN`, so no secrets are needed. The first push creates
the `therion` package as private; make it public under the package's **Package settings** to let
others pull it without logging in.

Updating Therion
----------------

The release check above does step 1 and 2 as a pull request: review it, fill in the changelog entry and
merge it. To update by hand:

1. Move the submodule to the new release tag and commit it:

   ```sh
   git -C therion fetch --tags
   git -C therion checkout vX.Y.Z
   git commit -am "Upgrade Therion to X.Y.Z"
   ```

2. Add an entry to `CHANGELOG.md`, update the version tags in this README and the image tag in
   `action.yml`.
3. Push to `main`. GitHub Actions builds, tests and publishes `X.Y.Z`, `X.Y.Z-alpine`, `latest` and
   `alpine`, then tags and releases `X.Y.Z` so the action can be used as
   `MobiusCraftFlip/therion-container-next@X.Y.Z`.
4. To list the release on GitHub Marketplace, edit it on GitHub and tick **Publish this Action to the
   GitHub Marketplace** (see below).

GitHub Marketplace
------------------

Listing a release on Marketplace can only be done from GitHub's release form, not from a workflow or the
API. For each release:

1. Open the release under **Releases** and click **Edit**.
2. Tick **Publish this Action to the GitHub Marketplace**. The first time, GitHub asks you to accept the
   Marketplace Developer Agreement, which needs two-factor authentication on your account. Choose the
   categories (for example *Utilities*).
3. Click **Update release**.

The listing uses the `name` in `action.yml`, which must be unique on Marketplace: `Compile with Therion`
belongs to the upstream repository's action, so this one is `Build with Therion`.

Check upstream's release notes (`therion/CHANGES`) and build setup (`therion/CMakeLists.txt`,
`therion/cmake/`) for new dependencies. For example, 6.4 started linking against Magick++.
