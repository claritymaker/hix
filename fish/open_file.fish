#!/usr/bin/env fish
# ~/.config/yazelix/fish/open_file.fish

# Open a file in Helix, integrating with Yazi and Zellij
source ~/.config/yazelix/fish/utils.fish  # Import utility functions
source ~/.config/yazelix/fish/zellij_utils.fish  # Import Zellij helpers

function main
    set file_path $argv[1]
    
    echo "DEBUG: file_path received: $file_path, type: "(test -d $file_path && echo "dir" || echo "file")
    
    if not test -e $file_path
        echo "Error: File path $file_path does not exist"
        return 1
    end

    # Capture YAZI_ID from Yazi's pane
    set yazi_id $YAZI_ID
    if test -z "$yazi_id"
        echo "Warning: YAZI_ID not set in this environment. Yazi navigation may fail."
    end

    # Move focus and check Helix status
    find_helix
    set running_command (get_running_command)

    # Open file based on whether Helix is already running
    if is_hx_running $running_command
        open_in_existing_helix $file_path
    else
        open_new_helix_pane $file_path $yazi_id
    end
end

# Run main if script is executed directly
if test (count $argv) -gt 0
    main $argv
end