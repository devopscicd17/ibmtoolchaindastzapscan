#!/usr/bin/env bash
#export environment variables
bash ./export.sh

#==========
# Selenium
#==========
echo "Installing Selenium!"
mkdir -p /opt/selenium
wget --no-verbose http://selenium-release.storage.googleapis.com/3.14/selenium-server-standalone-3.14.0.jar  -O /opt/selenium/selenium-server-standalone.jar && echo 'Selenium Installed successfully' || echo "Selenium installation failed"

#============================================
# Google Chrome - not able to find cleaner way yet
#============================================
echo $'[google-chrome] \n
name=google-chrome \n
baseurl=http://dl.google.com/linux/chrome/rpm/stable/x86_64 \n
enabled=1 \n
gpgcheck=1 \n
gpgkey=https://dl.google.com/linux/linux_signing_key.pub \n' > /etc/yum.repos.d/google-chrome.repo

yum -y install --allowerasing \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/xdg-utils-1.1.3-10.el9.noarch.rpm \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-fonts-common-2.1.3-5.el9.noarch.rpm \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-mono-fonts-2.1.3-5.el9.noarch.rpm \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-sans-fonts-2.1.3-5.el9.noarch.rpm \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-serif-fonts-2.1.3-5.el9.noarch.rpm \
  https://mirror.stream.centos.org/9-stream/AppStream/x86_64/os/Packages/liberation-fonts-2.1.3-5.el9.noarch.rpm
yum -y install \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/mesa-vulkan-drivers-23.1.4-2.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/vulkan-loader-1.2.148.0-1.el8.x86_64.rpm

yum install -y -q google-chrome-stable && echo 'Chrome installed successfully' || echo "Chrome installation failed"

# #============================================
# # Chrome webdriver
# #============================================
# install jq for parsing purpose
yum -y -q install jq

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

#install xvfb
# shellcheck disable=SC2028
yum install -y -q libXScrnSaver \
  mesa-libgbm nss at-spi2-atk libX11-xcb \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/libxkbfile-1.1.0-1.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/libXdmcp-1.1.3-1.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/libXfont2-2.0.3-2.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/xorg-x11-xkb-utils-7.7-28.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/xorg-x11-server-common-1.20.11-22.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/xorg-x11-server-Xvfb-1.20.11-22.el8.x86_64.rpm \
&& echo 'XVFB installed successfully' || echo "ERROR: XVFB installation failed"

yum install -y -q \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/libraw1394-2.1.2-5.el8.x86_64.rpm \
  https://yum.oracle.com/repo/OracleLinux/OL8/appstream/x86_64/getPackage/libavc1394-0.5.4-7.el8.x86_64.rpm \
&& echo 'libraw1394 & libavc1394 installed successfully' || echo "ERROR: libraw1394 & libavc1394 installation failed"

# shellcheck disable=SC2016
nohup sh -c 'xvfb-run --server-args="$DISPLAY -screen 0 $GEOMETRY -ac +extension RANDR"' >/dev/null 2>&1 &
nohup sh -c 'java -jar /opt/selenium/selenium-server-standalone.jar -port 4444' >/dev/null 2>&1 &

npmExists='npm -v'
if ! $npmExists
then
    echo "npm could not be found"
    exit
fi

#install protractor command
npm install -g protractor && echo 'Protractor Installed successfully' || echo "Protractor installation failed"

#run protractor to browse page via zap proxy
protractorConfigFile='../uiscripts/conf/protractorConfig.js'
protractor $protractorConfigFile && echo 'Pages browsed successfully' && exit 0 || echo "Page browsing failed"
