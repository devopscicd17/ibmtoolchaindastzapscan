#!/bin/false
# shellcheck disable=SC1008,SC1090,SC2046,SC2086,SC2155,SC2128 shell=bash
# shebang to indicate if can only be invoked using source . command

# compute the location of this file that has been sourced
if [[ "$BASH_SOURCE" = /* ]]; then
  location=$(dirname $BASH_SOURCE)
else
  location=$(dirname $(realpath $(pwd)/$BASH_SOURCE))
fi

# Ensure jq is here as required in chrome_install.sh script
# shellcheck disable=SC2230
if ! which jq &>/dev/null; then
  if yum --help &>/dev/null; then
    echo "Installing jq using yum..."
    yum install -y -q jq
  else
    echo "Installing jq using apt-get..."
    apt-get -qq update && apt-get install -qq -y jq
  fi
fi

# Ensure python3 >= 3.8.10 is there
# shellcheck disable=SC2230
install_python="yes"
# shellcheck disable=SC2230
if which python3 &>/dev/null; then
  versions=$(mktemp)
  echo "3.8.10" >> $versions
  python3 --version | awk '{print $2}' >> $versions
  # using sort --version-sort to sort the files in versions number
  # if the first is 3.8.10 then installed version is at least this one
  minimal_version=$(sort --version-sort $versions | head --lines=1)
  if [ "$minimal_version" == "3.8.10" ]; then
    install_python="no"
  fi
fi
if [ "$install_python" == "yes" ]; then
  if yum --help &>/dev/null; then
    echo "Installing Python 3.8 using yum..."
    yum install -y -q python38
    update-alternatives --set python3 /usr/bin/python3.8
    #
  else
    echo "Installing Python 3 using apt-get..."
    apt-get -qq update && apt-get install -qq -y python
  fi
fi

echo ""
python3 --version
echo ""

# Ensure pip3 is there
# shellcheck disable=SC2230
if ! which pip3 &>/dev/null; then
  if yum --help &>/dev/null; then
    echo "Installing pip3 using yum..."
    yum install -y -q python3-pip
  else
    echo "Installing pip3 using apt-get..."
    apt-get -qq update && apt-get -qq -y install python3-pip
  fi
fi

echo ""
pip3 -V
echo ""

echo "Installing Chrome web driver (by sourcing $location/chrome_install.sh)..."
# shellcheck source=./chrome_install.sh
source "$location/chrome_install.sh"
echo ""

echo "Starting Chrome web driver (by sourcing $location/chrome_start.sh)..."
# shellcheck source=./chrome_start.sh
source "$location/chrome_start.sh"
echo ""

echo "Installing Selenium Python package..."
pip3 install selenium
echo ""

export APP_URL
APP_URL=$(get_env app-url)
echo "APP_URL: $APP_URL"
echo ""
