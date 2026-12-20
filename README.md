# Yet Another Cache Cleaner
Simple and minimal cache cleaner root module for Android. Tested on KernelSU but likely works just fine on Magisk and APatch.

# What does it do?
As the name suggests, it cleans apps' storage cache and it also runs `fstrim` on `/data` and `/cache` partitions.

# Why?
Because you generally need a cache cleaner, otherwise your social media apps will flood your storage with months of old cached content which you will never need.

# Why this module though?
Because every cache cleaner module I tried did it the wrong way, either too aggressively (e.g. removing `/data/dalvik-cache` which just forces Android to recompile it again, resulting in slower startups of apps and unnecessary storage wear), or too frequently (caching isn't a bad thing, apps do it to avoid writing frequently needed stuff to storage repeatedly which means faster loading and less storage wear. You need to remove cache only when it is old enough that it becomes irrelevant).

This module does it right and in moderation.

# How does it work?
Apps store most of the cache in two locations:
- `/data/data/package-name/cache`
- `/storage/emulated/0/Android/data/package-name/cache`
  
This module however doesn't remove those directories manually, instead, it calls Android's own cache cleaning command: `cmd package trim-caches LIMIT`. This is the safest and most effective way to remove cache.

The limit is the free-space threshold at which Android stops cleaning. Setting it to 999G means it never stops early, so the full cache is cleared.

This and simple `fstrim` for both `/data` and `/cache`, Android already runs `fstrim` periodically, but an extra pass doesn't hurt. That is all the module does.

The module has an action button which you can use to trigger a manual clean or schedule automatic cleaning, for the reasons above, I do recommend cleaning every 60 days at least, or 90 days if you have plenty of storage and do not necessarily need to free space.

The automatic cleaning is triggered by the `service.sh` script in the module, the script runs once every boot, performs the scheduled clean if one is configured and due, and then exits. It doesn't keep running in the background.

# Installation
1. Download the module zip from this repository.
2. Open your root manager (KernelSU, Magisk, or APatch) and flash the zip.
3. When prompted, you can choose an interval for automatic cleaning, or decline automatic cleaning and use the action button whenever you want to clean.
4. Reboot your device.

# Limitations
The module depends on a command call in Android, so if the Android version you are running doesn't support it, cleaning will just fail, this is not destructive though, the module will do nothing basically. I have tested the module on Android 10 and Android 16 and it works on both, and reportedly it should work on Android 6 and above (untested).

# To-Do
1. apply a support check during installation to ensure the cache cleaning command is supported, abort otherwise.

# License
GPLv3
