How to publish
==============

1. Update the Therion's version number in `README.md`, `Dockerfile` and `action.yml`
2. Tag the repository with the same version then push.
3. Wait github for the successfull build
4. On Github open tag pages, create a release from latest TAG, then `Publish release`.

Forgejo (Woodpecker)
--------------------

1. Move the `therion` submodule to the new release tag (`git -C therion checkout vX.Y.Z`) and commit it.
2. Push to `main`. Woodpecker builds the image, pushes `forge.scoutdev.org/orson/therion:X.Y.Z`, `:latest`
   and `:<commit>`, then compiles some samples with it.
