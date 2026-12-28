set -l root (mktemp -d)
mkdir -p "$root/from" "$root/to" "$root/bin"
set -l original_path $PATH
set -gx JUMP_TEST_LOG "$root/jump.log"
printf '#!/bin/sh\necho chdir >> "$JUMP_TEST_LOG"\n' > "$root/bin/jump"
chmod +x "$root/bin/jump"

functions -e __z_on_variable_pwd __zoxide_hook __jump_add jump
builtin cd "$root/from"
set -lx PATH (mktemp -d)

__z_cd "$root/to"
set -l no_hook_status $status
@test "z cd succeeds without a Jump hook or jump executable" 0 = $no_hook_status
@test "z cd without a Jump hook reaches the target" "$root/to" = "$PWD"

builtin cd "$root/from"
function __jump_add --on-variable PWD
    status --is-command-substitution; and return
    echo hook >> "$JUMP_TEST_LOG"
    jump chdir
end

: > "$JUMP_TEST_LOG"
__z_cd "$root/to"
set -l cd_status $status
set -l hook_log (string collect <"$JUMP_TEST_LOG")

@test "z cd succeeds with a stale Jump hook and no jump executable" 0 = $cd_status
@test "z cd reaches the target with a stale Jump hook" "$root/to" = "$PWD"
@test "z cd tracks the previous directory with a stale Jump hook" "$root/from" = "$__z_dirprev"
@test "z cd skips the stale Jump hook without jump" 1 -eq (string match -q '*hook*' -- "$hook_log"; echo $status)

set -l before $PWD
__z_cd "$root/missing"
set -l failure_status $status

@test "z cd preserves failure without jump" 1 = $failure_status
@test "failed z cd leaves PWD unchanged" "$before" = "$PWD"

set -lx PATH "$root/bin" $original_path
: > "$JUMP_TEST_LOG"
__z_cd "$root/from"
set -l jump_log (string collect <"$JUMP_TEST_LOG")

@test "z cd preserves Jump tracking when jump is available" 0 -eq (string match -q '*chdir*' -- "$jump_log"; echo $status)
