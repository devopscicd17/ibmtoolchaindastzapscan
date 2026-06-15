#!/bin/false
# shellcheck disable=SC1008,SC1090,SC2046,SC2086,SC2155,SC2128,SC2154 shell=bash
# shebang to indicate if can only be invoked using source . command

if [ -n "$cluster_ingress_subdomain" ]; then
  if [ -f "$complementary_values_yaml_file" ]; then
    yq eval --inplace '.ingress.enabled=true' "$complementary_values_yaml_file"
    yq eval --inplace '.service.type="ClusterIP"' "$complementary_values_yaml_file"
  fi
fi
