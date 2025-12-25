#!/bin/bash
set -e

echo "================================"
echo "Hibir Flutter - Development Setup"
echo "================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Update system packages
echo -e "${BLUE}[1/5] Updating system packages...${NC}"
sudo apt-get update >/dev/null 2>&1

# Install dependencies
echo -e "${BLUE}[2/5] Installing dependencies (git, curl, unzip, java 21)...${NC}"
sudo apt-get install -y git curl unzip openjdk-21-jdk-headless >/dev/null 2>&1

# Install Flutter
echo -e "${BLUE}[3/5] Installing Flutter...${NC}"
if ! command -v flutter &> /dev/null; then
    mkdir -p ~/flutter
    cd ~/flutter
    git clone https://github.com/flutter/flutter.git --depth 1 -b stable . 2>/dev/null || true
    echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
    export PATH="$HOME/flutter/bin:$PATH"
else
    echo "Flutter already installed"
fi

# Setup Android SDK
echo -e "${BLUE}[4/5] Setting up Android SDK...${NC}"
mkdir -p $HOME/android-sdk
cd $HOME/android-sdk

if [ ! -f cmdline-tools/latest/bin/sdkmanager ]; then
    # Download Android cmdline-tools with retries
    echo "Downloading Android command-line tools..."
    for attempt in 1 2 3; do
        curl -L --progress-bar -o cmdline-tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip" && break
        if [ $attempt -lt 3 ]; then
            echo "Download failed, retrying... ($attempt/3)"
            rm -f cmdline-tools.zip
            sleep 2
        fi
    done
    
    if [ ! -f cmdline-tools.zip ] || [ ! -s cmdline-tools.zip ]; then
        echo "Error: Failed to download Android cmdline-tools"
        exit 1
    fi
    
    unzip -q cmdline-tools.zip
    rm cmdline-tools.zip
    mkdir -p cmdline-tools/latest
    mv cmdline-tools/* cmdline-tools/latest/ 2>/dev/null || true
fi

# Accept licenses and install components (Android 13 / API 33)
echo -e "${BLUE}[5/5] Installing Android components...${NC}"
yes | $HOME/android-sdk/cmdline-tools/latest/bin/sdkmanager --licenses >/dev/null 2>&1 || true
$HOME/android-sdk/cmdline-tools/latest/bin/sdkmanager \
    "platform-tools" \
    "build-tools;33.0.2" \
    "build-tools;28.0.3" \
    "platforms;android-33" \
    "platforms;android-36" \
    "sources;android-33" \
    "extras;google;m2repository" \
    "extras;android;m2repository" \
    "cmdline-tools;latest" >/dev/null 2>&1 || true

# Set environment variables
export ANDROID_HOME=$HOME/android-sdk
export ANDROID_SDK_ROOT=$HOME/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export FLUTTER_HOME=$HOME/flutter
export PATH="$FLUTTER_HOME/bin:$HOME/android-sdk/platform-tools:$HOME/android-sdk/cmdline-tools/latest/bin:$PATH"

# Add to bashrc for future sessions
cat >> ~/.bashrc << 'EOF'
export ANDROID_HOME=$HOME/android-sdk
export ANDROID_SDK_ROOT=$HOME/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export FLUTTER_HOME=$HOME/flutter
export PATH="$FLUTTER_HOME/bin:$HOME/android-sdk/platform-tools:$HOME/android-sdk/cmdline-tools/latest/bin:$PATH"
EOF

echo ""
echo -e "${GREEN}✓ Setup complete!${NC}"
echo ""
echo "Running diagnostics..."
echo ""
flutter doctor -v
echo ""
echo -e "${GREEN}All set! You can now develop with Flutter.${NC}"
