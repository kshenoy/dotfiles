function clod --description 'Create-or-resume a named Claude session, pinned to a stable session ID'
    set -l name $argv[1]
    # Claude Code names a project's folder after its path, with everything but letters and digits turned into "-".
    # A repo's Claude worktrees (where `claude rc` puts phone-started sessions) get folders of their own, so
    # search those too.
    set -l enc (string replace -ra '[^a-zA-Z0-9]' - -- (pwd))
    set -l proj_dir ~/.claude/projects/$enc
    set -l proj_dirs $proj_dir $proj_dir--claude-worktrees-*
    set -l match (find $proj_dirs -maxdepth 1 -name '*.jsonl' 2>/dev/null | xargs -r grep -ls "\"customTitle\":\"$name\"" 2>/dev/null | grep -v '\.orphaned-' | xargs -r ls -t | head -1)
    set -l id ""
    set -l session_dir ""
    if test -n "$match"
        set id (basename $match .jsonl)
        set -l match_dir (dirname $match)
        if test $match_dir != $proj_dir
            # Resume in the worktree it belongs to. If that has been removed, Claude Code resumes it here.
            for dir in (grep -o '"cwd":"[^"]*"' $match | string replace -r '^"cwd":"(.*)"$' '$1' | sort -u)
                if test (string replace -ra '[^a-zA-Z0-9]' - -- $dir) = (basename $match_dir); and test -d $dir
                    set session_dir $dir
                end
            end
        end
    end
    if test -z "$id"
        # No existing session under this name yet - just start one fresh. (No bootstrap dance here: that
        # used to exist purely so tmux-resurrect would always have a stable `--resume` argv to replay even
        # if a reboot landed mid-bootstrap. Callers are static now (tmuxp), so nothing captures/replays argv.)
        claude --name $name --remote-control
    else
        # Resuming by session ID (not name) keeps this pinned to one exact conversation forever - names get
        # reused across many unrelated sessions over time, which eventually makes `--resume <name>` ambiguous
        # and forces an interactive picker.
        # --resume alone doesn't restore customTitle, so pass --name explicitly - otherwise the session comes
        # back nameless (needing a manual /rename) and drops out of future grep-by-name lookups above.
        # --remote-control is also explicit here: resuming doesn't reliably auto-reconnect it the way a fresh
        # session does under remoteControlAtStartup, so relying on the setting alone left these panes silently
        # unreachable from mobile after every reboot.
        test -n "$session_dir"; and pushd $session_dir
        claude --resume $id --name $name --remote-control
        test -n "$session_dir"; and popd
    end
end
