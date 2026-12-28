function __z_cd -d "Change directory and track the previous directory"
    set -l cur (pwd)
    if functions -q __jump_add; and not command -sq jump
        # Jump's PWD hook skips command substitutions. Avoid calling its
        # missing executable while still changing the parent shell's PWD.
        set -l _z_cd_output (builtin cd -- $argv[1]); or return
    else
        builtin cd -- $argv[1]; or return
    end
    set -gx __z_dirprev $cur
end
