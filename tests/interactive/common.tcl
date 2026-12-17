# Sourced by every interactive test. The runner starts each test in a fresh directory that is also
# $HOME, so the prompt is `~> `, or `~ [n]> ` after a non-zero status; $VSH is the binary under
# test.
#
# Every program a test starts has arguments no other process has (`sleep 37.17`), so a test that
# fails can end what it started, and one that passes can check that nothing it started is left.

set timeout 5
log_user 0
set started {}

# Remembers that a test starts `command`, to be ended if the test fails.
proc starts {command} {
    global started
    lappend started $command
}

proc end_started {} {
    global started
    foreach command $started { catch {exec pkill -f "^$command\$"} }
}

proc fail {message} {
    global expect_out
    puts "FAILED: $message"
    if {[info exists expect_out(buffer)]} {
        puts "  last output: [string map {"\r" "\\r" "\n" "\\n" "\033" "\\e"} $expect_out(buffer)]"
    }
    catch {close}
    end_started
    exit 1
}

# Waits for output matching the regular expression `pattern`; `what` names it in a failure.
proc output {pattern what} {
    expect {
        -re $pattern {}
        timeout { fail "no $what" }
        eof { fail "vsh ended before $what" }
    }
}

proc prompt {{status ""}} {
    if {$status eq ""} {
        output {~( \[[0-9]+\])?> $} "prompt"
    } elseif {$status == 0} {
        output {~> $} "prompt with status 0"
    } else {
        output "~ \\\[$status\\\]> \$" "prompt with status $status"
    }
}

# Types `line` and Enter at the prompt.
proc type {line} {
    send "$line\r"
    set special {\\ \\\\ \[ \\\[ \] \\\] ( \\( ) \\) . \\. * \\* + \\+ ? \\? $ \\$ | \\|}
    output "[string map $special $line]\r+\n" "echo of '$line'"
}

proc ended {} {
    expect {
        eof {}
        timeout { fail "vsh did not end" }
    }
    catch {wait}
}

# Fails if a program the test started is still running.
proc none_left {} {
    global started
    after 200
    foreach command $started {
        if {![catch {exec pgrep -f "^$command\$"}]} { fail "'$command' is still running" }
    }
}

spawn -noecho $env(VSH)
prompt
