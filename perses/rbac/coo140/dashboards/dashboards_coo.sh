#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

oc new-project perses-dev 2>/dev/null || oc project perses-dev

echo ""
echo "Applying dashboards and datasources to namespace: perses-dev"
echo "============================================================"

# List of YAML files to apply
YAML_FILES=(
    "openshift-cluster-sample-dashboard.yaml"
    "perses-dashboard-sample.yaml"
    "prometheus-overview-variables.yaml"
    "thanos-compact-overview-1var.yaml"
    "thanos-querier-datasource.yaml"
)

# Apply each file with namespace replaced
for file in "${YAML_FILES[@]}"; do
    echo "Applying $file..."
    oc apply -f "$SCRIPT_DIR/$file"
done

echo ""
echo "Done!"
