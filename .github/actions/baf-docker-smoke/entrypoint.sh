#!/bin/sh
set -eu

package="${1:-lodash@4.17.11}"
ca_file="${PSE_CA_CERT_FILE:-/github/workspace/.baf-docker-action-runtime/pse.crt}"
proxy="${HTTPS_PROXY:-${https_proxy:-}}"

if [ -z "${proxy}" ]; then
  echo "BAF Docker action requires HTTPS_PROXY or https_proxy." >&2
  exit 1
fi

if [ ! -s "${ca_file}" ]; then
  echo "BAF Docker action cannot read the staged PSE CA certificate." >&2
  exit 1
fi

export NODE_EXTRA_CA_CERTS="${ca_file}"
export npm_config_cafile="${ca_file}"
export npm_config_proxy="${HTTP_PROXY:-${http_proxy:-${proxy}}}"
export npm_config_https_proxy="${proxy}"

archive_dir="$(mktemp -d)"
trap 'rm -rf "${archive_dir}"' EXIT

echo "Downloading ${package} from inside the Docker-based action through PSE."
npm pack "${package}" --ignore-scripts --pack-destination "${archive_dir}"

archive="$(find "${archive_dir}" -type f -name '*.tgz' -print -quit)"
if [ -z "${archive}" ] || [ ! -s "${archive}" ]; then
  echo "The Docker-based action did not produce a package archive." >&2
  exit 1
fi

echo "Docker-based action downloaded and verified $(basename "${archive}")."
