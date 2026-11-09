Therion Container
=================

Container images for [Therion](https://github.com/therion/therion), the cave survey processing and
mapping tool, built by Woodpecker CI and published to the Forgejo container registry at
`forge.scoutdev.org/orson/therion`.

The image's entrypoint is `therion`, and it includes everything Therion needs to produce maps and
models: TeX Live (pdfTeX and MetaPost), PROJ, ImageMagick and Ghostscript.

Images
------

| Tag                                         | Base             | Notes                                |
|---------------------------------------------|------------------|--------------------------------------|
| `6.4.1`, `latest`, `<commit>`               | Ubuntu 26.04 LTS | Includes the Survex tools            |
| `6.4.1-alpine`, `alpine`, `<commit>-alpine` | Alpine 3.24      | Smaller; musl libc, no Survex tools¹ |

¹ Alpine's packaged MetaPost can't typeset labels, so the Alpine image uses TeX Live's own `mpost`
build (verified against TeX Live's package database) instead.

The version tag follows the Therion release in the `therion` submodule. `<commit>` is the full hash of
the commit in this repository that the image was built from.

Run with Docker
---------------

Mount your project directory anywhere in the container (`/opt` below) and pass the `.thconfig` file as
you would to `therion`:

	docker run --rm -v "$PWD:/opt" --workdir /opt forge.scoutdev.org/orson/therion:6.4.1 project.thconfig

PROJ downloads transformation grids (for example for `cs osgb:*`) from https://cdn.proj.org on first
use, so the container needs network access for projects that use them.

Use in Woodpecker CI
--------------------

Woodpecker replaces the image's entrypoint with a shell when a step has `commands`, so call `therion`
yourself. A `.woodpecker.yml` that builds a survey on every push to `main` and on manual runs:

```yaml
when:
  - event: push
    branch: main
  - event: manual

steps:
  - name: build
    image: forge.scoutdev.org/orson/therion:6.4.1   # or 6.4.1-alpine
    # Version tags are rebuilt in place when the image changes; always fetch the latest.
    pull: true
    commands:
      - therion --version
      - cd survey                 # directory containing the .thconfig
      - therion project.thconfig
      - mkdir -p ../dist && cp *.pdf *.3d ../dist/

  # Later steps share the workspace, so they can publish dist/ (for example
  # as a Forgejo release or to a static site).
```

If the package is private, add `forge.scoutdev.org` under the repository's **Registries** in
Woodpecker, with a Forgejo user and a token that has `read:package`.

Building
--------

Therion is a git submodule, so clone with it:

	git clone --recurse-submodules https://forge.scoutdev.org/orson/therion-container.git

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

`.woodpecker.yml` runs on pushes to `main`, tags and manual runs. It builds the Ubuntu and Alpine
images in parallel, pushes them with the tags above, and then runs `check-image.sh` with each pushed
image: it compiles every project in Therion's `samples` directory and fails if any of them fails.

It needs a repository secret `forgejo_token`: a Forgejo access token with `write:package`.

Updating Therion
----------------

1. Move the submodule to the new release tag and commit it:

   ```sh
   git -C therion fetch --tags
   git -C therion checkout vX.Y.Z
   git commit -am "Upgrade Therion to X.Y.Z"
   ```

2. Add an entry to `CHANGELOG.md` and update the version tags in this README.
3. Push to `main`. Woodpecker builds and publishes `X.Y.Z`, `X.Y.Z-alpine`, `latest` and `alpine`.

Check upstream's release notes (`therion/CHANGES`) and build setup (`therion/CMakeLists.txt`,
`therion/cmake/`) for new dependencies. For example, 6.4 started linking against Magick++.
