# Changelog

All notable changes to docker container and github action will be documented in this file.  
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed
- Moved to GitHub ([MobiusCraftFlip/therion-container-next](https://github.com/MobiusCraftFlip/therion-container-next)),
  a fork of [matteopic/therion-container](https://github.com/matteopic/therion-container)
- Images are built, tested and published by GitHub Actions (`.github/workflows/build.yml`) to
  `ghcr.io/mobiuscraftflip/therion`, replacing Woodpecker CI and the Forgejo registry; images are
  tested before they are pushed, and pull requests are built and tested without publishing

- Alpine image based on Alpine 3.25

### Added
- GitHub Action (`action.yml`) that compiles a project with the published image, with an optional
  `working-directory` input
- Daily check for new Therion releases (`.github/workflows/therion-release.yml`) that opens a tested
  upgrade pull request, and Dependabot updates for the workflows' actions and the Alpine base image

- Speed and size comparison of the Ubuntu and Alpine images in the README

### Fixed
- `check-image.sh` fails when it finds no sample projects (for example when the submodule isn't
  checked out), instead of passing with 0 projects

### Removed
- Woodpecker CI pipeline (`.woodpecker.yml`)

## [6.4.1] - 2026-11-08

### Changed
- Upgrade Therion to 6.4.1
- Based on Ubuntu 26.04 LTS
- Runtime libraries are derived from the built binary (`ldd` + `dpkg -S`) instead of hard-coded package names
- Install `ca-certificates` so PROJ can download transformation grids
- Link against Magick++ (new Therion 6.4 dependency) and build only the `therion` target
- Build flags follow upstream's Ubuntu 24.04 CI job (bundled Catch2, warnings as errors)

### Added
- Woodpecker CI pipeline publishing to the Forgejo container registry (`forge.scoutdev.org/orson/therion`)
- Alpine Linux 3.24 variant (`Dockerfile.alpine`), published as `<version>-alpine` and `alpine`
  - uses TeX Live's musl `mpost` build, as Alpine's MetaPost 2.11 omits the `\mpxshipout` macros
    needed for labels
- `check-image.sh` (used by CI and `compose.yml`) compiles every project in Therion's `samples`
  directory and exits non-zero if any fails

### Removed
- GitHub Action (`action.yml`), the GitHub Actions Docker Hub workflow and `PUBLISHING.md`; images are
  built by Woodpecker and published to the Forgejo registry only

## [6.3.4] - 2025-04-09

### Changed
- Upgrade Therion to 6.3.4

## [6.3.3] - 2025-04-09

### Changed
- Upgrade Therion to 6.3.3

## [6.3.2] - 2025-04-09

### Changed
- Upgrade Therion to 6.3.2

## [6.3.1] - 2025-04-09

### Changed
- Upgrade Therion to 6.3.1

## [6.3.0] - 2025-04-09

### Changed
- Upgrade Therion to 6.3.0
- Based on Ubuntu 24.04 LTS
- Compiled with cmake

## [6.2.1-20240410] - 2024-04-10

### Fixed
- Rolled back Dockerfile without USER because it is a GitHub Actions requirement (#4)

## [6.2.1-slavic] - 2024-04-03

### Changed
- Added `texlive-lang-czechslovak` and `texlive-lang-cyrillic` packages (#2)
- Using `apt-get` instead of `apt` when building (#2)

## [6.2.1] - 2024-03-21

### Changed
- Upgrade Therion to 6.2.1
- Container runs with dedicated `therion` user