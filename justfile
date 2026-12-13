# `just gates`: the checks every change to main passes, in the build image
# tacplus.lock pins (the build pipeline, tacplus-dev/build) or locally.

# `tacplus` runs the release tacplus.lock pins (the build image's launcher, or
# the looper's); TACPLUS_BIN overrides it with a tacplus of your own.
TACPLUS := env_var_or_default("TACPLUS_BIN", "tacplus")

default: gates

# The pin: an exact release and the build image by digest (`tacplus pin` writes it).
check-pin:
  #!/usr/bin/env bash
  set -euo pipefail
  grep -Eq '^tacplus: [0-9]+\.[0-9]+\.[0-9]+$' tacplus.lock || { echo "check-pin: tacplus.lock names no exact tacplus release" >&2; exit 1; }
  grep -Eq '^build_image: [^[:space:]]+@sha256:[0-9a-f]{64}$' tacplus.lock || { echo "check-pin: tacplus.lock names no build image by digest" >&2; exit 1; }

# registry.yaml loads as an authority: tacplus syncs a consumer's lock from it
# and refuses a name or id that appears twice. The consumer lives under target/
# (not committed) so the containerised tacplus sees it.
check-registry:
  #!/usr/bin/env bash
  set -euo pipefail
  dir="{{justfile_directory()}}/target/registry-check"
  rm -rf "$dir" && mkdir -p "$dir"
  printf 'registries:\n  - %s\n' "{{justfile_directory()}}" > "$dir/registry.yaml"
  cd "$dir" && {{TACPLUS}} registry --proto-dir .

# Verify that registering a vservice preserves every service's fleet_built reason.
check-registry-roundtrip:
  #!/usr/bin/env bash
  set -euo pipefail
  mkdir -p target
  dir=$(mktemp -d target/registry-roundtrip.XXXXXX)
  trap 'rm -rf "$dir"' EXIT
  cp registry.yaml "$dir/"
  "{{TACPLUS}}" registry register roundtripprobe --kind vservice --contract ./roundtripprobe --proto-dir "$dir"
  grep -Fxq '    - name: roundtripprobe' "$dir/registry.yaml" || { echo "register did not write roundtripprobe" >&2; exit 1; }
  sed '/^vservices:$/,$d' registry.yaml > "$dir/services.before"
  sed '/^vservices:$/,$d' "$dir/registry.yaml" > "$dir/services.after"
  diff -u "$dir/services.before" "$dir/services.after"

# Regression set from #29. Additional fleet-built services are welcome.
check-fleet-declarations:
  #!/usr/bin/env bash
  set -euo pipefail
  awk '
    /^vservices:/ { exit }
    /^    - name: / { service = $3 }
    /^      fleet_built: [^ ]/ { declared[service] = 1 }
    END {
      n = split("eventbus gateway kernel llmproxy opa operator stratum webapp", required)
      for (i = 1; i <= n; i++) {
        if (!(required[i] in declared)) {
          print "missing fleet_built reason for " required[i] > "/dev/stderr"
          failed = 1
        }
      }
      exit failed
    }
  ' registry.yaml

gates: check-pin check-registry check-fleet-declarations

clean:
  rm -rf target
