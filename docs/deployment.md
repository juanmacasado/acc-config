# Deployment and rollback

Requirements: root access, ACC `v2025.5.18-6.5.1-rc26`, and USB debugging authorized.

> [!IMPORTANT]
> Profiles are device-specific. The kernel controls differ, so never deploy one device's profile to the other.

> [!NOTE]
> These steps have not been run end to end on a device. Keep the backup created below and verify the result.

The examples use the OnePlus 12. For the OnePlus 7, replace `oneplus12` with `oneplus7` and deploy its three plugins, `ctrl-files.sh`, `op7-polarity.sh` and `op7-rearm.sh`, instead of `op12-fcc.sh`.

## Deploy

Copy the files to the device:

```bash
adb push devices/oneplus12/config.txt devices/oneplus12/plugins/op12-fcc.sh /data/local/tmp/
```

Open a root shell (`adb shell`, then `su`) and run:

```sh
A=/data/adb/vr25/acc-data
cp "$A/config.txt" "$A/config.txt.bak"
cat /data/local/tmp/config.txt > "$A/config.txt"
cp /data/local/tmp/op12-fcc.sh "$A/plugins/"
chmod 644 "$A/plugins/op12-fcc.sh"
/dev/acc -D restart
```

On the OnePlus 12, also make sure `$A/.restrict-nobind` does not exist. While it is present, ACC does not use `restrict_cur`. If you find it, delete it and restart ACC.

## Verify

In the root shell:

```sh
/dev/acc -D
cat /sys/class/power_supply/battery/current_now
```

With a charger connected and the battery below 75%, the reading should not exceed 1,250 mA. Negative values mean the battery is charging.

On the OnePlus 12, both of these should return `1`:

```sh
cat /proc/oplus-votable/VOOC_DISABLE/force_active
cat /proc/oplus-votable/UFCS_DISABLE/force_active
```

From the computer, `scripts/acc-sync.sh diff` should report `in sync`.

## Roll back

To restore the previous profile, run in the root shell:

```sh
A=/data/adb/vr25/acc-data
cat "$A/config.txt.bak" > "$A/config.txt"
/dev/acc -D restart
```

To remove only the OnePlus 12 current-limit fix and keep the rest of the profile:

```bash
adb push devices/oneplus12/tools/revert.sh /data/local/tmp/
```

```bash
echo 'sh /data/local/tmp/revert.sh' | adb shell su
```

This restores fast charging, and with it battery currents above 1,250 mA.
