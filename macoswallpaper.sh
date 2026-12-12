#!/bin/zsh
# Sets the company wallpaper on a Mac. Deployed through Intune as a shell script.
# In Intune, set "Run script as signed-in user" to Yes.

set -e

# Change this to your own image link. Include a SAS token on the end if the
# container is not set to anonymous read.
IMAGE_URL="https://<yourstorageaccount>.blob.core.windows.net/wallpaper/home-wallpaper.png"

LOCAL_PATH="$HOME/Library/Company"
IMAGE_FILE="$LOCAL_PATH/wallpaper.png"

# Make the folder if it is not there already
mkdir -p "$LOCAL_PATH"

# Download the image.
# -f makes curl fail on a broken link (404, 403) so Intune shows an error,
# instead of saving the error page as the wallpaper.
curl -fsSL "$IMAGE_URL" -o "$IMAGE_FILE"

# Check what we downloaded really is an image
if ! file "$IMAGE_FILE" | grep -qiE 'image|PNG|JPEG'; then
    echo "Downloaded file is not an image. Check IMAGE_URL." >&2
    exit 1
fi

# Set the wallpaper on every desktop (screen)
osascript <<EOF
tell application "System Events"
    set desktopCount to count of desktops
    repeat with desktopNumber from 1 to desktopCount
        tell desktop desktopNumber
            set picture to POSIX file "$IMAGE_FILE"
        end tell
    end repeat
end tell
EOF

echo "Wallpaper set to $IMAGE_FILE"
