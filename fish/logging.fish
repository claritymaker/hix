#!/usr/bin/env fish
# ~/.config/yazelix/fish/logging.fish

# Logging utility module

function log_to_file
    set log_name $argv[1]
    set message $argv[2]
    
    set log_dir "$HOME/.config/yazelix/logs"
    set log_file "$log_dir/$log_name"
    
    # Check if log file exists and is larger than 0.5MB, then truncate
    if test -f $log_file
        set file_size (stat -f%z $log_file 2>/dev/null || stat -c%s $log_file 2>/dev/null)
        if test $file_size -gt 524288  # 0.5MB in bytes
            tail -n 1000 $log_file > $log_file.tmp
            mv $log_file.tmp $log_file
        end
    end
    
    # Create log directory if it doesn't exist
    mkdir -p $log_dir
    
    # Get timestamp and append to log file
    set timestamp (date "+%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] $message" >> $log_file
end

# Initialize log directory
set log_dir "$HOME/.config/yazelix/logs"
mkdir -p $log_dir