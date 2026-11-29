
#!/bin/bash

NAMESPACE="$1"

if [ -z "$NAMESPACE" ]; then
    echo "Usage: $0 <namespace>"
    exit 1
fi

echo "Fetching deployment CPU and Memory details from namespace: $NAMESPACE"
echo "=========================================================================="

printf "%-30s %-15s %-15s %-15s %-15s\n" \
"DEPLOYMENT" "CPU_REQUEST" "CPU_LIMIT" "MEM_REQUEST" "MEM_LIMIT"

echo "--------------------------------------------------------------------------"

oc get deployments -n "$NAMESPACE" -o json | jq -r '
.items[] |
[
    .metadata.name,
    (
        [.spec.template.spec.containers[]?.resources.requests.cpu // "NotSet"]
        | join(",")
    ),
    (
        [.spec.template.spec.containers[]?.resources.limits.cpu // "NotSet"]
        | join(",")
    ),
    (
        [.spec.template.spec.containers[]?.resources.requests.memory // "NotSet"]
        | join(",")
    ),
    (
        [.spec.template.spec.containers[]?.resources.limits.memory // "NotSet"]
        | join(",")
    )
] | @tsv
' | while IFS=$'\t' read -r deployment cpu_req cpu_limit mem_req mem_limit
do
    printf "%-30s %-15s %-15s %-15s %-15s\n" \
    "$deployment" "$cpu_req" "$cpu_limit" "$mem_req" "$mem_limit"
done

echo "=========================================================================="

