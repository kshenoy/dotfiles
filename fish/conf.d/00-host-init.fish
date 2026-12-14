# Per-host configuration, selected by short hostname (`hostname -s`: macOS appends a network-dependent domain, e.g.
# ".localdomain", to the full name). Loads first so later conf.d files see what it sets (FZF_GIT_HOME,
# Homebrew's PATH entries). Each host owns its own FZF_GIT_HOME; 60-fzf.fish only consumes it. To add a machine, add a
# `case <hostname>` below.
switch (hostname -s)
    case MacBookPro
        eval (/opt/homebrew/bin/brew shellenv)

        set -gx FZF_GIT_HOME /opt/fzf-git.sh

        function gitn --wraps git --description 'git for the Coppermind notes repo'
            git -C ~/Documents/Notes/Coppermind $argv
        end

    case services
        set -gx FZF_GIT_HOME ~/.local/share/fzf-git.sh

        function gitn --wraps git --description 'git for the Coppermind notes repo'
            git -C ~/Coppermind $argv
        end
end
