#!/usr/bin/env fish
# ~/.config/yazelix/fish/reveal_in_yazi.fish

source ~/.config/yazelix/fish/logging.fish  # Import logging module

# Navigate Yazi to the directory of the current Helix buffer
function main
    set buffer_name $argv[1]
    
    log_to_file "reveal_in_yazi.log" "Starting reveal_in_yazi.fish with buffer_name: $buffer_name"
    
    if test -z "$buffer_name"
        log_to_file "reveal_in_yazi.log" "Error: Buffer name not provided"
        echo "Error: Buffer name not provided"
        return 1
    end
    
    # Normalize buffer name (expand ~ if present)
    if string match -q "*~*" $buffer_name
        set normalized_buffer_name (string replace "~" $HOME $buffer_name)
    else
        set normalized_buffer_name $buffer_name
    end
    
    log_to_file "reveal_in_yazi.log" "Trying to resolve path using PWD: $PWD"
    
    # Resolve full path
    if string match -q "/*" $normalized_buffer_name
        # Already absolute path
        set full_path $normalized_buffer_name
    else
        # Relative path, join with PWD
        set full_path "$PWD/$normalized_buffer_name"
    end
    
    log_to_file "reveal_in_yazi.log" "Resolved full path: $full_path"
    
    if not test -e $full_path
        log_to_file "reveal_in_yazi.log" "Error: Resolved path $full_path does not exist"
        echo "Error: Resolved path '$full_path' does not exist"
        return 1
    end
    
    set dir (dirname $full_path)
    log_to_file "reveal_in_yazi.log" "Path exists, extracted directory: '$dir'"
    
    if test -z "$YAZI_ID"
        log_to_file "reveal_in_yazi.log" "Error: YAZI_ID not set"
        echo "Error: YAZI_ID not set. reveal-in-yazi requires that you open helix from yazelix's yazi."
        return 1
    end
    
    log_to_file "reveal_in_yazi.log" "YAZI_ID found: $YAZI_ID"
    log_to_file "reveal_in_yazi.log" "Navigating Yazi to directory: $dir"
    
    ya emit-to $YAZI_ID cd $dir
    zellij action move-focus left
    
    log_to_file "reveal_in_yazi.log" "Yazi navigation completed successfully"
end

# Run main if script is executed directly
if test (count $argv) -gt 0
    main $argv
end