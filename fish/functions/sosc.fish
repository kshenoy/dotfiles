function sosc --description 'Re-source config.fish and every conf.d file, in load order'
    source ~/.config/fish/config.fish
    for f in ~/.config/fish/conf.d/*.fish
        source $f
    end
end
