#!/usr/bin/env bash

tool_type="selenium"
test_evidence_type="com.ibm.acceptance_tests"

params=(
  --tool-type "$tool_type" \
  --status "pending" \
  --evidence-type "$test_evidence_type" \
)
while read -r artifact; do
    params+=(--assets "$artifact":"artifact")
done < <(list_artifacts)
collect-evidence "${params[@]}"

echo "Running UI test using Selenium..."
python3 "$WORKSPACE/$PIPELINE_CONFIG_REPO_PATH/acceptance-test/experience_test.py" > "$WORKSPACE/acceptance-tests.log" 2>&1

exit_code=$?
echo ""

status="success"
if [ $exit_code == "0" ]; then
  echo "Selenium tests completed OK..."
else
  echo "Error executing Selenium tests !!!"
  status="failure"
fi
echo ""
cat "$WORKSPACE/acceptance-tests.log"
echo ""

params=(
  --tool-type "$tool_type" \
  --status "$status" \
  --evidence-type "$test_evidence_type" \
  --attachment "$WORKSPACE/acceptance-tests.log" \
)
while read -r artifact; do
    params+=(--assets "$artifact":"artifact")
done < <(list_artifacts)
collect-evidence "${params[@]}"

echo "Saving results..."
save_result acceptance-test "$WORKSPACE/acceptance-tests.log"

exit $exit_code
