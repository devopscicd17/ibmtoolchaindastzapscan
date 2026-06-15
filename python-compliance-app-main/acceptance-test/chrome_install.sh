#!/usr/bin/env bash

# Remove existing downloads and binaries so we can start from scratch
if yum --help &>/dev/null; then
  yum remove -y -q google-chrome-stable
else
  apt-get -y -qq remove google-chrome-stable
fi
rm -f ~/chromedriver_linux64.zip
rm -f /usr/local/bin/chromedriver

# Install dependencies & chrome
if yum --help &>/dev/null; then
  yum install -y -q unzip
  yum install -y -q java-1.8.0-openjdk

  # procedure from hello-compliance-app/scripts/zap/uiscripts/run.sh
  yum -y install --allowerasing \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/xdg-utils-1.1.3-10.el9.noarch.rpm \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-fonts-common-2.1.3-5.el9.noarch.rpm \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-mono-fonts-2.1.3-5.el9.noarch.rpm \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-sans-fonts-2.1.3-5.el9.noarch.rpm \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-serif-fonts-2.1.3-5.el9.noarch.rpm \
    https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-fonts-2.1.3-5.el9.noarch.rpm

  # shellcheck disable=SC2016
  printf '[google-chrome]\nname=google-chrome\nbaseurl=https://dl.google.com/linux/chrome/rpm/stable/$basearch\nenabled=1\ngpgcheck=1\ngpgkey=https://dl-ssl.google.com/linux/linux_signing_key.pub' >> /etc/yum.repos.d/google-chrome.repo

  yum install -y -q google-chrome-stable
else
  apt-get update -y -qq
  apt-get install -y -qq unzip openjdk-8-jre-headless libxi6 libgconf-2-4 xvfb
  curl -sS -o - https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add
  # shellcheck disable=SC2024
  echo "deb https://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google-chrome.list
  apt-get -y -qq update
  apt-get -y install google-chrome-stable
fi

# Version are in the form MAJOR.MINOR.BUILD.PATCH
CHROME_EXACT_VERSION="$(google-chrome --version | awk '{print $3}')"

echo "Installing Chrome web driver for Chrome version $CHROME_EXACT_VERSION..."

# Find the chrome drivers versions and downloads
known_good_versions_with_downloads_json=$(mktemp)
curl -sS -o "$known_good_versions_with_downloads_json" https://googlechromelabs.github.io/chrome-for-testing/known-good-versions-with-downloads.json
CHROME_DRIVER_DOWNLOAD_URL=$(jq -r --arg chrome_version "$CHROME_EXACT_VERSION" '.versions[] | select(.version == $chrome_version) | .downloads.chromedriver[] | select(.platform == "linux64") | .url' "$known_good_versions_with_downloads_json")
if [ -z "$CHROME_DRIVER_DOWNLOAD_URL" ]; then
  # Remove patch number and look for a Chrome driver
  CHROME_MAJOR_MINOR_BUILD_VERSION=$(echo "$CHROME_EXACT_VERSION" | awk -F. '{print $1"."$2"."$3}')
  echo "Looking for Chrome Web Driver for Chrome versions $CHROME_MAJOR_MINOR_BUILD_VERSION.XXX"
  CHROME_DRIVER_DOWNLOAD_URL=$(jq -r --arg chrome_version "$CHROME_MAJOR_MINOR_BUILD_VERSION" '[.versions[] | select(.version | startswith($chrome_version)) | .downloads.chromedriver[] | select(.platform == "linux64") | .url] | first//empty' "$known_good_versions_with_downloads_json")
  if [ -z "$CHROME_DRIVER_DOWNLOAD_URL" ]; then
    # Remove build & patch numbers and look for a Chrome driver
    CHROME_MAJOR_MINOR_VERSION=$(echo "$CHROME_EXACT_VERSION" | awk -F. '{print $1"."$2}')
    echo "Looking for Chrome Web Driver for Chrome versions $CHROME_MAJOR_MINOR_VERSION.XXX.XXX"
    CHROME_DRIVER_DOWNLOAD_URL=$(jq -r --arg chrome_version "$CHROME_MAJOR_MINOR_VERSION" '[.versions[] | select(.version | startswith($chrome_version)) | .downloads.chromedriver[] | select(.platform == "linux64") | .url] | first//empty' "$known_good_versions_with_downloads_json")
    if [ -z "$CHROME_DRIVER_DOWNLOAD_URL" ]; then
      # Remove minor, build & patch numbers and look for a Chrome driver
      CHROME_MAJOR_VERSION=$(echo "$CHROME_EXACT_VERSION" | awk -F. '{print $1}')
      echo "Looking for Chrome Web Driver for Chrome versions $CHROME_MAJOR_VERSION.XXX.XXX.XXX"
      CHROME_DRIVER_DOWNLOAD_URL=$(jq -r --arg chrome_version "$CHROME_MAJOR_VERSION" '[.versions[] | select(.version | startswith($chrome_version)) | .downloads.chromedriver[] | select(.platform == "linux64") | .url] | first//empty' "$known_good_versions_with_downloads_json")
      if [ -z "$CHROME_DRIVER_DOWNLOAD_URL" ]; then
        # fallback to a good known version
        echo "No chrome driver version download url found for Chrome $CHROME_MAJOR_VERSION"
        CHROME_DRIVER_DOWNLOAD_URL="https://edgedl.me.gvt1.com/edgedl/chrome/chrome-for-testing/117.0.5938.88/linux64/chromedriver-linux64.zip"
        echo "Fall back download url will be $CHROME_DRIVER_DOWNLOAD_URL"
      fi
    fi
  fi
fi

# Install ChromeDriver.
wget "$CHROME_DRIVER_DOWNLOAD_URL" -P ~/ -O ~/chromedriver_linux64.zip
unzip -o ~/chromedriver_linux64.zip -d ~/
rm -f ~/chromedriver_linux64.zip
mv -f ~/chromedriver-linux64/chromedriver /usr/local/bin/chromedriver
chown root:root /usr/local/bin/chromedriver
chmod 0755 /usr/local/bin/chromedriver
