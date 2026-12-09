Usage
===
make noble
make run-noble

Resolute (Ubuntu 26.04)
-----------------------

- `make run-resolute-keep` keeps the container and any packages you install
  in it. After `exit`, run the same command to reopen it. The first run uses
  the existing `deb:resolute` image or builds it if needed.
- `make run-resolute` starts a disposable session. Docker removes that
  container on exit, leaving the image and the saved container alone.
- `make remove-resolute` deletes the saved container after you exit it.
  This discards packages installed in that container, but leaves the image
  and files in bind mounts (such as `/source`) alone.

Rebuilding `deb:resolute` does not update the saved container. To start over
with the rebuilt image, remove the saved container and run `make run-resolute-keep` again.

Chives on Resolute
------------------

Run `make run-chives` to open a shell in the mounted
`/source/gits/canonical/oem-python-chives` checkout using `deb:resolute-chives`,
built from `Dockerfile.chives`. Ubuntu 26.04 packages supply the dependencies;
the runner installs only the local checkout with pip in offline mode, without
`uv`. Run `chives-copy-package` directly in the shell.
`make run-resolute` still uses the separate `deb:resolute` packaging image.

For live lookups, put `CHIVES_LP_CONSUMER_KEY`, `CHIVES_LP_ACCESS_TOKEN`,
`CHIVES_LP_ACCESS_SECRET`, and `CHIVES_CESG_URL` in
`/work/init/dotfiles_c/pes/chives.env`. Use Bash `NAME='value'` assignments
with no spaces around `=`, and keep the file private. `make run-chives` mounts
it read-only and the runner sources it before opening the shell. Only use a
file you trust, since Bash executes commands in a sourced file. Use
`make run-chives CHIVES_ENV_FILE=/path/to/chives.env` to choose another file.
For devel-to-staging copies, set `CHIVES_PROD_REPO` to the container path of
the `oem-archive` production checkout. Use `--dry-run` to preview without
submitting a request.
