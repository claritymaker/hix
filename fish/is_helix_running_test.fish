#!/usr/bin/env fish

# Run this with `fish ~/.config/yazelix/fish/is_helix_running_test.fish`

# Import the function to test from utils.fish
source ~/.config/yazelix/fish/utils.fish

# Define test cases as arrays
function test_cases
    # Format: input expected description
    echo "hx" "true" "Basic 'hx' command"
    echo "HX" "true" "Uppercase 'HX'"
    echo "hx " "true" "hx with trailing space"
    echo " hx" "true" "hx with leading space"
    
    # Path cases for 'hx'
    echo "/hx" "true" "hx at root"
    echo "/usr/local/bin/hx" "true" "Full path to hx"
    echo "./hx" "true" "Relative path to hx"
    echo "../hx" "true" "Parent directory hx"
    echo "some/path/to/hx" "true" "Nested path to hx"
    
    # With arguments for 'hx'
    echo "hx ." "true" "hx with current directory"
    echo "hx file.txt" "true" "hx with file argument"
    echo "hx -c theme:base16" "true" "hx with flag"
    echo "hx --help" "true" "hx with long flag"
    echo "/usr/local/bin/hx --version" "true" "Full path hx with flag"
    
    # Basic cases for 'helix'
    echo "helix" "true" "Basic 'helix' command"
    echo "HELIX" "true" "Uppercase 'HELIX'"
    echo "helix " "true" "helix with trailing space"
    echo " helix" "true" "helix with leading space"
    
    # Path cases for 'helix'
    echo "/helix" "true" "helix at root"
    echo "/usr/local/bin/helix" "true" "Full path to helix"
    echo "./helix" "true" "Relative path to helix"
    echo "../helix" "true" "Parent directory helix"
    echo "some/path/to/helix" "true" "Nested path to helix"
    
    # With arguments for 'helix'
    echo "helix ." "true" "helix with current directory"
    echo "helix file.txt" "true" "helix with file argument"
    echo "helix -c theme:base16" "true" "helix with flag"
    echo "helix --help" "true" "helix with long flag"
    echo "/usr/local/bin/helix --version" "true" "Full path helix with flag"
    
    # Negative cases
    echo "vim" "false" "Different editor"
    echo "echo hx" "false" "hx in echo command"
    echo "echo helix" "false" "helix in echo command"
    echo "path/with/hx/in/middle" "false" "hx in middle of path"
    echo "path/with/helix/in/middle" "false" "helix in middle of path"
    echo "hx_file" "false" "hx as part of filename"
    echo "helix_file" "false" "helix as part of filename"
    echo "not_helix" "false" "helix as part of word"
end

# Run tests
function run_tests
    set passed_count 0
    set test_data (test_cases)
    set n_tests (math (count $test_data) / 3)
    
    # Process test data in groups of 3 (input, expected, description)
    for i in (seq 1 3 (count $test_data))
        set input $test_data[$i]
        set expected $test_data[(math $i + 1)]
        set description $test_data[(math $i + 2)]
        
        echo "Testing: $description"
        
        # Run the test and capture result
        if is_hx_running $input
            set result "true"
        else
            set result "false"
        end
        
        # Check if result matches expected
        if test "$result" = "$expected"
            set passed_count (math $passed_count + 1)
            echo "Passed test #$passed_count of $n_tests: $description"
        else
            echo "FAILED: $description - Expected $expected, got $result"
            exit 1
        end
        echo ""
    end
    
    echo "Total tests passed: $passed_count"
end

# Main test runner
function main
    echo "Running tests for is_hx_running function..."
    run_tests
    echo "All tests completed!"
end

# Run main if script is executed directly
if status is-interactive
    main
else
    main
end