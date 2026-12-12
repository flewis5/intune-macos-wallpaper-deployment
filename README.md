# Deploy a company wallpaper to Macs with Intune

A simple, hands-on guide to pushing a company wallpaper to managed Macs using a shell script in Microsoft Intune. It's written for anyone learning Intune, whatever your IT role, especially if you don't get much hands-on time with macOS.

## What's in this repo

| File | What it does |
|------|--------------|
| `macoswallpaper.sh` | Downloads the wallpaper image and sets it on every screen for the signed-in user |
| `pppc-system-events.mobileconfig` | Optional profile that stops macOS asking the user for permission when the script runs |

## How it works

1. The script downloads an image from Azure Blob Storage into `~/Library/Company/wallpaper.png`.
2. It checks the download really is an image.
3. It uses AppleScript (through **System Events**) to set that image as the wallpaper on every screen.

## Before you start

You need:

- A Mac enrolled in Intune
- An Azure Storage account to host the image
- Rights to create scripts and configuration profiles in Intune

## Step 1: Host the image

1. In the Azure portal, open your storage account and create a container called `wallpaper`.
2. Upload your image, for example `home-wallpaper.png`.
3. Make sure Macs can download it. Either:
   - set the container access level to **Blob (anonymous read for blobs only)**, or
   - create a **SAS token** for the file and add it to the end of the URL.
4. Copy the image URL and open it in a private browser window. If the image shows, it works.

## Step 2: Edit the script

Open `macoswallpaper.sh`. The link uses an example storage account called `contosowallpaper`. Replace it with your own storage account name:

```zsh
IMAGE_URL="https://contosowallpaper.blob.core.windows.net/wallpaper/home-wallpaper.png"
```

## Step 3: (Recommended) Deploy the PPPC profile

The script controls **System Events**, so macOS may show the user a pop-up asking to allow it. This profile allows it in the background.

1. Go to **Intune admin centre > Devices > macOS > Configuration > Create > New policy**.
2. Profile type: **Templates > Custom**.
3. Name it `macOS - PPPC System Events`.
4. Upload `pppc-system-events.mobileconfig`. Deployment channel: **Device channel**.
5. Assign it to the same group as the script.

Deploy this **before** the script so the permission is already in place.

> Tip: to check the Intune agent's code requirement on a Mac, run
> `codesign -dr - "/Library/Intune/Microsoft Intune Agent.app"`
> and compare it with the one in the profile.

## Step 4: Add the script to Intune

1. Go to **Intune admin centre > Devices > macOS > Shell scripts > Add**.
2. **Basics:** name it `macOS - Set Company Wallpaper`.
3. **Script settings:**

| Setting | Value | Why |
|---------|-------|-----|
| Upload script | `macoswallpaper.sh` | |
| Run script as signed-in user | **Yes** | The wallpaper belongs to the user. If this is No, it runs as root and sets root's wallpaper, so nobody sees a change |
| Hide script notifications on devices | Yes | Keeps it quiet for the user |
| Script frequency | Not configured, or Every 1 day | "Not configured" runs it once. Daily puts the wallpaper back if users change it |
| Max number of times to retry if script fails | 3 | |

4. **Assignments:** assign to a test group first, then roll out wider.
5. **Review + create.**

## Step 5: Test it

1. On the Mac, open **Company Portal** and click **Check status** to sync now. Otherwise scripts can take up to around 8 hours.
2. Check the image is there: `ls ~/Library/Company/`
3. Check the desktop has changed.
4. In Intune, open the script and look at **Device status**.

## Troubleshooting

| Problem | What to check |
|---------|---------------|
| Script shows as failed | Logs at `/Library/Logs/Microsoft/Intune/IntuneMDMDaemon*.log`. Search for the script name |
| "Downloaded file is not an image" | The URL is wrong, or the container isn't public and there's no SAS token |
| User gets a "control System Events" pop-up | Deploy the PPPC profile in Step 3 |
| Wallpaper only changed on one Space | Known macOS behaviour on Sonoma and later. Log out and back in |
| Nothing happens at all | Check **Run script as signed-in user** is set to **Yes** |

## Going further: lock the wallpaper

This script sets the wallpaper but users can still change it. To lock it:

1. Create a **Settings catalog** profile for macOS.
2. Add **Desktop > Override Picture Path** and set it to `/Users/<username>/Library/Company/wallpaper.png`, or copy the image to a shared location such as `/Library/Desktop Pictures/` and point to that.
3. The image must already be on the Mac before this profile applies, so let the script run first.

## Licence

Free to use and adapt.
