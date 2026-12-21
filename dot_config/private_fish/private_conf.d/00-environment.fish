if not set -q __USER_ENV_D_LOADED
    set -l _gen /usr/lib/systemd/user-environment-generators/30-systemd-environment-d-generator
    if test -x $_gen
        set -l _pairs (sh -c '
            out=$("'"$_gen"'") || exit 0
            keys=$(printf "%s\n" "$out" | sed -n "s/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p")
            eval "$out"
            for k in $keys; do
                eval "v=\$$k"
                printf "%s=%s\0" "$k" "$v"
            done
        ' | string split0)
        for pair in $_pairs
            set -l kv (string split -m 1 '=' -- $pair)
            if test (count $kv) -eq 2
                set -gx $kv[1] $kv[2]
            end
        end
        set -gx __USER_ENV_D_LOADED 1
    end
end
