#!/usr/bin/env fish
# ~/.config/yazelix/fish/zellij_utils.fish

source ~/.config/yazelix/fish/logging.fish

# Get the tab name based on Git repo or working directory
function get_tab_name
    set working_dir $argv[1]
    
    set git_root (git rev-parse --show-toplevel 2>/dev/null | string trim)
    
    if test -n "$git_root" -a "$git_root" != "fatal"
        log_to_file "open_helix.log" "Git root found: $git_root"
        basename $git_root
    else
        set basename_dir (basename (string trim $working_dir))
        log_to_file "open_helix.log" "No valid Git repo, using basename of $working_dir: $basename_dir"
        if test -z "$basename_dir"
            echo "unnamed"
        else
            echo $basename_dir
        end
    end
end

# Focus the helix pane
function find_helix
    zellij action move-focus right
    zellij action move-focus up
    zellij action move-focus up
    zellij action move-focus up
    zellij action move-focus up
    zellij action move-focus up
end

# Get the running command from the second Zellij client
function get_running_command
    set list_clients_output (zellij action list-clients | sed -n '2p')
    
    # Extract everything after the first two columns (similar to nushell's parse regex)
    echo $list_clients_output | sed 's/^\S\+\s\+\S\+\s\+//'
end

# Open a file in an existing Helix pane and rename tab
function open_in_existing_helix
    set file_path $argv[1]
    
    log_to_file "open_helix.log" "Starting open_in_existing_helix with file_path: $file_path"
    
    # Determine working directory
    if test -e $file_path -a -d $file_path
        set working_dir $file_path
    else
        set working_dir (dirname $file_path)
    end
    
    log_to_file "open_helix.log" "Calculated working_dir: $working_dir"
    
    if not test -e $file_path
        log_to_file "open_helix.log" "Error: File path $file_path does not exist"
        echo "Error: File path $file_path does not exist"
        return 1
    end
    
    log_to_file "open_helix.log" "File path validated as existing"
    
    set tab_name (get_tab_name $working_dir)
    log_to_file "open_helix.log" "Calculated tab_name: $tab_name"
    
    # Send Escape to enter command mode
    zellij action write 27
    log_to_file "open_helix.log" "Sent Escape (27) to enter command mode"
    
    # Send cd command
    set cd_cmd ":cd \"$working_dir\""
    zellij action write-chars $cd_cmd
    log_to_file "open_helix.log" "Sent cd command: $cd_cmd"
    zellij action write 13
    log_to_file "open_helix.log" "Sent Enter (13) for cd command"
    
    # Send open command
    set open_cmd ":open \"$file_path\""
    zellij action write-chars $open_cmd
    log_to_file "open_helix.log" "Sent open command: $open_cmd"
    zellij action write 13
    log_to_file "open_helix.log" "Sent Enter (13) for open command"
    
    # Rename tab
    zellij action rename-tab $tab_name
    log_to_file "open_helix.log" "Renamed tab to: $tab_name"
    
    log_to_file "open_helix.log" "Commands executed successfully"
end

# Open a new pane and set up Helix with Yazi integration, renaming tab
function open_new_helix_pane
    set file_path $argv[1]
    set yazi_id $argv[2]
    
    # Determine working directory  
    if test -e $file_path -a -d $file_path
        set working_dir $file_path
    else
        set working_dir (dirname $file_path)
    end
    
    log_to_file "open_helix.log" "Attempting to open new pane with YAZI_ID=$yazi_id for file=$file_path"
    
    set tab_name (get_tab_name $working_dir)
    log_to_file "open_helix.log" "Calculated tab_name: $tab_name"
    
    # Try to use helix first, fallback to hx if not found
    if command -v helix >/dev/null
        set editor_command "helix"
    else
        set editor_command "hx"
    end
    
    set cmd "env YAZI_ID=$yazi_id $editor_command '$file_path'"
    
    log_to_file "open_helix.log" "Using editor command: $editor_command"
    log_to_file "open_helix.log" "Preparing command: fish -c \"$cmd\""
    
    # Execute zellij run command
    zellij run --name "helix" --cwd $working_dir -- fish -c $cmd
    log_to_file "open_helix.log" "Command executed successfully: fish -c \"$cmd\""
    
    # Rename tab
    zellij action rename-tab $tab_name
    log_to_file "open_helix.log" "Renamed tab to: $tab_name"
end