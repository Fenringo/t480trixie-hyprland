#!/usr/bin/env bash
# Section 02: Boot login greeter configs (greetd + cage + gtkgreet, Catppuccin Mocha).

mkdir -p "$C/greetd" "$HOME/.local/bin"

install_cfg "config/greetd/gtkgreet.css" "$C/greetd/gtkgreet.css"
install_cfg "config/greetd/environments" "$C/greetd/environments"
install_cfg "config/greetd/launch-greeter" "$C/greetd/launch-greeter" 0755
install_cfg "config/greetd/launch-cage" "$C/greetd/launch-cage" 0755
install_cfg "config/greetd/config.toml" "$C/greetd/config.toml"

install_bin "bin/apply-greeter"
