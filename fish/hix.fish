function hix -a hix_path
    if zellij list-sessions -n -s | grep -qx hix
        zellij --session hix action new-tab --cwd "$hix_path" --layout ~/.config/yazelix/zellij/layouts/yazelix.kdl
    else
        cd "$hix_path"
        zellij --config-dir ~/.config/yazelix/zellij attach --create hix options --default-layout yazelix
    end
end
