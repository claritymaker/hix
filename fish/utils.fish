#!/usr/bin/env fish

# Utility functions for Yazelix

# Check if Helix (hx or helix) is running in a Zellij pane based on client output
function is_hx_running
    set list_clients_output $argv[1]
    
    # Trim and convert to lowercase
    set cmd (echo $list_clients_output | string trim | string lower)
    
    # Split the command into parts
    set parts (string split " " $cmd)
    
    # Check if any part ends with 'hx', 'helix' or is 'hx', 'helix'
    set has_hx_paths false
    set has_helix_paths false
    for part in $parts
        if string match -q "*/hx" $part
            set has_hx_paths true
        end
        if string match -q "*/helix" $part
            set has_helix_paths true
        end
    end
    set has_hx (test $has_hx_paths = true -o $has_helix_paths = true && echo true || echo false)
    
    set is_hx_cmd false
    set is_helix_cmd false
    for part in $parts
        if test "$part" = "hx"
            set is_hx_cmd true
        end
        if test "$part" = "helix"
            set is_helix_cmd true
        end
    end
    set is_hx (test $is_hx_cmd = true -o $is_helix_cmd = true && echo true || echo false)
    
    set has_or_is_hx (test $has_hx = true -o $is_hx = true && echo true || echo false)
    
    # Find the position of 'hx' or 'helix' in the parts
    set hx_positions
    set index 1
    for part in $parts
        if test "$part" = "hx" -o "$part" = "helix"
            set hx_positions $hx_positions $index
        else if string match -q "*/hx" $part -o string match -q "*/helix" $part
            set hx_positions $hx_positions $index
        end
        set index (math $index + 1)
    end
    
    # Check if 'hx' or 'helix' is the first part or right after a path
    set is_hx_at_start false
    if test (count $hx_positions) -gt 0
        set hx_position $hx_positions[1]
        if test $hx_position -eq 1
            set is_hx_at_start true
        else if test $hx_position -gt 1
            set prev_index (math $hx_position - 1)
            set prev_part $parts[$prev_index]
            if string match -q "*/" $prev_part
                set is_hx_at_start true
            end
        end
    end
    
    set result (test $has_or_is_hx = true -a $is_hx_at_start = true && echo true || echo false)
    
    # Debug info
    echo "input: list_clients_output = $list_clients_output"
    echo "treated input: cmd = $cmd"
    echo "  parts: $parts"
    echo "  has_hx: $has_hx"
    echo "  is_hx: $is_hx"
    echo "  has_or_is_hx: $has_or_is_hx"
    echo "  hx_positions: $hx_positions"
    echo "  is_hx_at_start: $is_hx_at_start"
    echo "  Final result: $result"
    echo ""
    
    test $result = true
end
