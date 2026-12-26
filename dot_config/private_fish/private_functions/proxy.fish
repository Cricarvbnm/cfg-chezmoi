function proxy --description 'Temporarily set, unset, or display terminal proxy environment variables'
    set -l proxy_vars HTTP_PROXY HTTPS_PROXY ALL_PROXY http_proxy https_proxy all_proxy
    set -l display_vars $proxy_vars NO_PROXY no_proxy

    if test (count $argv) -gt 1
        echo "Usage: proxy [<url> | off | unset | clear | -h | --help]" >&2
        return 1
    end

    if test (count $argv) -eq 1
        switch $argv[1]
            case -h --help
                echo "Usage: proxy [<url> | off | unset | clear | -h | --help]"
                echo ""
                echo "  proxy           Show current proxy environment variables"
                echo "  proxy <url>     Temporarily set proxy variables for this terminal"
                echo "  proxy off       Temporarily unset proxy variables (keeps NO_PROXY)"
                return 0
            case off unset clear
                # Only clear proxy URL variables; keep NO_PROXY/no_proxy intact.
                for var in $proxy_vars
                    set -ge $var
                end
            case '-*'
                echo "proxy: unknown option '$argv[1]'" >&2
                echo "Usage: proxy [<url> | off | unset | clear | -h | --help]" >&2
                return 1
            case ''
                echo "proxy: proxy URL cannot be empty (use 'proxy off' to unset)" >&2
                return 1
            case '*'
                # Export globally within the current fish session only (non-universal).
                for var in $proxy_vars
                    set -gx $var $argv[1]
                end
        end
    end

    for var in $display_vars
        if set -q $var
            printf '%-12s = %s\n' "$var" "$$var"
        else
            printf '%-12s = (unset)\n' "$var"
        end
    end
end
