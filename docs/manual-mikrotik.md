# MikroTik Manual

[English](manual-mikrotik.md) | [繁體中文](manual-mikrotik.zh-TW.md)

Tested with a MikroTik hEX (E50UG) and RouterOS 7.16.1.

1. Reset the router. Unplug the power, hold **Reset**, plug the power back in, and release the button after the USR LED blinks 5 times.

2. Connect your computer to port 2 and keep it on DHCP.

3. From the root of this repository, upload the configuration. The password is on the sticker under the router.

   ```bash
   scp -O configs/mikrotik/setup.rsc admin@192.168.88.1:setup.rsc
   ```

4. Apply it. The router restarts, and the password becomes empty.

   ```bash
   ssh admin@192.168.88.1 '/system reset-configuration no-defaults=yes skip-backup=yes run-after-reset=setup.rsc'
   ```

5. Reconnect the cable and check the new address:

   ```bash
   ping 192.168.0.1
   ```
