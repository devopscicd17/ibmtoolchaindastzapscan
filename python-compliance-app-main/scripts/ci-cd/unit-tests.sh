#!/usr/bin/env bash

# ensure python version 3.11 is installed
# see https://us-south.git.cloud.ibm.com/open-toolchain/compliance-commons/-/blob/master/doc/utils__tool-utilities.md
source "${COMMONS_PATH}/utils/tool-utilities.sh"
ensure-tool-is-installed "python" "3.11"

echo ""
python3 --version
echo ""

echo ""
pip3 -V
echo ""

echo "Installing required modules..."
pip3 install flask
pip3 install prometheus_client
pip3 install flasgger
pip3 install ibmcloudenv
echo ""

echo "Executing unit-tests..."
python3 -W ignore::ResourceWarning -m unittest discover -s tests -v -p "*.py" > "$WORKSPACE/unit-tests.log" 2>&1

exit_code=$?
status="success"
if [ $exit_code == "0" ]; then
  echo "Unit tests completed OK..."
else
  echo "Error executing unit tests !!!"
  status="failure"
fi
echo ""
cat "$WORKSPACE/unit-tests.log"
echo ""

collect-evidence \
    --tool-type "unittest" \
    --status "$status" \
    --evidence-type "com.ibm.unit_tests" \
    --asset-type "repo" \
    --asset-key "app-repo" \
    --attachment "$WORKSPACE/unit-tests.log"

echo "Saving results..."
save_result test "$WORKSPACE/unit-tests.log"

exit $exit_code
