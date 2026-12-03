#!/usr/bin/env bash
# C-g is a prefix for the chords below and in fzf/key-bindings.bash. While it's still bound to `abort`, readline can't
# tell a lone C-g from the start of a chord, so it fires `abort` once `keyseq-timeout` (500ms) passes between keys and
# the rest of the chord is lost. Unbinding it removes the ambiguity, so the chords work at any typing speed.
# Side effect: C-g no longer cancels incremental search (C-r / C-s); ESC ends it but keeps the matched line.
bind -m emacs-standard -r '\C-g'
bind -m emacs-standard -x '"\C-g\C-g\C-s": "git st"'
bind -m emacs-standard -x '"\C-g\C-g\C-h": "git lg"'
