#!/usr/bin/env bash
#
# Usage:
#   ./scripts/smoketest.sh
#   ./scripts/smoketest.sh --clean-install                        # clear and re-sync dependencies
#   ./scripts/smoketest.sh --genes=ENSG00000169174,ENSG00000167207 # only write results for these genes
#   ./scripts/smoketest.sh --output-dir=data/smoke                 # write smoke test data elsewhere
#   ./scripts/smoketest.sh --rebuild-gene-models                   # rebuild instead of reusing gene models
#   ./scripts/smoketest.sh --datasets GP2                          # only run, build and playwright test these datasets
#   ./scripts/smoketest.sh --datasets GP2 --headed                 # other arguments go to `playwright test`
set -euo pipefail

cd "$(dirname "$0")/.."

clean_install=false
pipeline_args=()
datasets=()
args=()
while [ "$#" -gt 0 ]; do
  arg="$1"
  shift
  case "$arg" in
    --datasets)
      pipeline_args+=("$arg")
      while [ "$#" -gt 0 ] && [[ "$1" != --* ]]; do
        pipeline_args+=("$1")
        datasets+=("$1")
        shift
      done
      ;;
    --clean-install) clean_install=true ;;
    --genes=*|--output-dir=*|--rebuild-gene-models) pipeline_args+=("$arg") ;;
    *) args+=("$arg") ;;
  esac
done

if [ "${#datasets[@]}" -gt 0 ]; then
  read -r -a all_browsers <<< "$(node -p "require('./src/browsers/browsers').join(' ')")"
  dataset_browsers=()
  for dataset in "${datasets[@]}"; do
    for browser in "${all_browsers[@]}"; do
      if [ "$dataset" = "$browser" ]; then
        dataset_browsers+=("$browser")
      fi
    done
  done
  if [ "${#dataset_browsers[@]}" -eq 0 ]; then
    echo "error: none of the datasets (${datasets[*]}) has a browser to build and test" >&2
    exit 1
  fi
  BUILD_BROWSERS=$(IFS=,; echo "${dataset_browsers[*]}")
  export BUILD_BROWSERS
  export E2E_BROWSERS="$BUILD_BROWSERS"
fi

if [ "$clean_install" = true ]; then
  cleanup_partial_install() {
    local exit_code=$?
    if [ "$exit_code" -ne 0 ]; then
      echo "==> Clean install interrupted; removing partial node_modules/.venv" >&2
      rm -rf node_modules .venv
    fi
  }
  trap cleanup_partial_install EXIT

  echo "==> Clean install: node_modules"
  rm -rf node_modules
  yarn install --frozen-lockfile --non-interactive --no-progress

  echo "==> Clean install: .venv"
  rm -rf .venv
  uv sync --locked --group dev
  echo "Reinstall the GCS connector now (see data_pipeline/README.md) if the pipeline fails to read gs:// paths."

  trap - EXIT
fi

if [ "${#pipeline_args[@]}" -eq 0 ]; then
  ./scripts/smoketest-pipeline.sh
else
  ./scripts/smoketest-pipeline.sh "${pipeline_args[@]}"
fi

if [ -n "${BUILD_BROWSERS:-}" ]; then
  echo "==> Building browsers: $BUILD_BROWSERS"
else
  echo "==> Building browsers"
fi
yarn run build

if [ "${#args[@]}" -eq 0 ]; then
  yarn run smoketest:frontend
else
  yarn run smoketest:frontend "${args[@]}"
fi
