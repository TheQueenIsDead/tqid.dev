# Trivy ignore policy, used by .github/actions/trivy. Drops findings that can't apply to a container.
#   https://trivy.dev/latest/docs/configuration/filtering/#by-rego

package trivy

import rego.v1

default ignore := false

# Kernel headers, which some base images ship. Their CVEs are in the kernel, and containers run the
# host's kernel, not this package's.
ignore if input.PkgName == "linux-libc-dev"
