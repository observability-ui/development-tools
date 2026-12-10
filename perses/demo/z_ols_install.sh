#!/bin/bash
set -euo pipefail

NAMESPACE="openshift-lightspeed"

echo "=== Installing OpenShift Lightspeed Operator ==="

oc apply -f - <<EOF
apiVersion: v1
kind: Namespace
metadata:
  name: ${NAMESPACE}
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: openshift-lightspeed
  namespace: ${NAMESPACE}
spec:
  targetNamespaces:
    - ${NAMESPACE}
  upgradeStrategy: Default
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: lightspeed-operator
  namespace: ${NAMESPACE}
spec:
  channel: stable
  installPlanApproval: Automatic
  name: lightspeed-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
EOF

echo "Waiting for the operator CSV to succeed..."
until oc get csv -n "${NAMESPACE}" -o jsonpath='{.items[?(@.spec.displayName=="OpenShift Lightspeed Operator")].status.phase}' 2>/dev/null | grep -q "Succeeded"; do
  echo "  waiting..."
  sleep 10
done
echo "Operator installed successfully."

echo ""
echo "=== Creating OpenAI credentials secret ==="
echo "Enter your OpenAI API key:"
read -rs OPENAI_API_KEY

oc create secret generic credentials \
  --from-literal=apitoken="${OPENAI_API_KEY}" \
  -n "${NAMESPACE}" \
  --dry-run=client -o yaml | oc apply -f -

echo ""
echo "=== Applying OLSConfig ==="

oc apply -f - <<EOF
apiVersion: ols.openshift.io/v1alpha1
kind: OLSConfig
metadata:
  name: cluster
spec:
  llm:
    providers:
      - credentialsSecretRef:
          name: credentials
        models:
          - name: gpt-5.4
        name: openai
        type: openai
        url: 'https://api.openai.com/v1'
  ols:
    defaultModel: gpt-5.4
    defaultProvider: openai
EOF

echo ""
echo "=== OpenShift Lightspeed installation complete ==="
