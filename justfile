# Run the acceptance features with cucumber, in the strict form: an undefined or
# pending step fails the run, and a scenario tagged @known-defect is left out.
# Runs directly when cucumber is on the path.
# Otherwise it runs this recipe again inside the project's development image
# with podman: localhost/dev-<name>:current, <name> being the project's top
# folder in lower case, or localhost/dev-default:current when that image does
# not exist. Arguments go to the runner. Added by features-scaffold.
[positional-arguments]
features *args:
    #!/usr/bin/env bash
    set -euo pipefail
    if command -v cucumber >/dev/null 2>&1; then
        export CUCUMBER_PUBLISH_QUIET="${CUCUMBER_PUBLISH_QUIET:-true}"
        exec cucumber --strict --tags 'not @known-defect' "$@"
    fi
    command -v podman >/dev/null 2>&1 || {
        echo "features: cucumber is not on the path and podman is not either" >&2
        exit 1
    }
    top="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
    common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null || echo "$top/.git")"
    main="$top"
    case "$common" in */.git) main="${common%/.git}" ;; esac
    name="$(basename "$main" | tr '[:upper:]' '[:lower:]')"
    image="localhost/dev-$name:current"
    podman image exists "$image" 2>/dev/null || image="localhost/dev-default:current"
    cmd=(podman run --rm --userns=keep-id -e HOME=/tmp -v "$top:$top:Z")
    case "$common/" in "$top"/*) ;; *) cmd+=(-v "$common:$common:z") ;; esac
    exec "${cmd[@]}" -w "$top" "$image" just features "$@"

# The RSpec tests. They delete files, so they run only in the check image.
# Outside it, this recipe builds that image and runs itself in a copy of the
# project, which changes nothing outside the container.
test:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -f /etc/deduplicate/check-image ]; then
        exec rspec
    fi
    command -v podman >/dev/null 2>&1 || {
        echo "test: this is not the check image, and podman is not on the path" >&2
        exit 1
    }
    podman build -t localhost/deduplicate-check:current -f containers/check/Containerfile containers/check
    exec podman run --rm --network none -v "$PWD:/src:ro" localhost/deduplicate-check:current \
        sh -c 'cp -r /src /tmp/work && cd /tmp/work && just test'

# Everything the check service runs on each pushed commit.
check: test features
