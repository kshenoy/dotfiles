# Loads after 00-host-init.fish, so these stay ahead of anything a host file prepends (e.g. Homebrew's shellenv).
# --global keeps PATH reproducible from this repo instead of persisting in the universal fish_user_paths.
fish_add_path --global ~/.local/bin ~/.cargo/bin
