function hix -a hix_path
    if zellij list-sessions -n -s | grep -qx hix
        zellij --session hix action new-tab --cwd "$hix_path" --layout ~/.config/hix/zellij/layouts/hix.kdl
    else
        cd "$hix_path"
        zellij --config-dir ~/.config/hix/zellij attach --create hix options --default-layout hix
    end
end
