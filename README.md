# git-alias-pack

Curated Git aliases plus a pre-push guard that blocks non-fast-forward pushes unless `ALLOW_FORCE_PUSH=1` is set.

## Install

```sh
git clone https://github.com/refl1/git-alias-pack.git
cd git-alias-pack
./install.sh
```

Run `./tests/test_install.sh` to verify the installation in a temporary home.
