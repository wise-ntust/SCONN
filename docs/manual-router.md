# Wi-Fi Router Version Manual

[English](manual-router.md) | [繁體中文](manual-router.zh-TW.md)

Set up three Archer C7 routers with OpenWrt 23.05.4. Check the sticker under the router: the hardware version must be `5.0`, because an image for another version can brick the device.

![Topology](assets/router/topology.png)

Finish the [MikroTik manual](manual-mikrotik.md) first. The setup turns off the firewall and uses open Wi-Fi, so use it only on an isolated network.

## 1. Flash OpenWrt

1. Open the [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org/). Select **Archer C7 v5** and version `23.05.4`, then download the **Factory** image.

2. Connect your computer to a LAN port and open `http://192.168.0.1`.

3. Go to **Advanced** > **System Tools** > **Firmware Upgrade** and upload the image. Do not turn off the power.

## 2. Install the packages

After the restart, connect the WAN port to the Internet and log in from a LAN port:

```bash
ssh root@192.168.1.1
```

On the Switch:

```bash
opkg update
opkg install openvswitch
/etc/init.d/firewall disable
```

On AP1 and AP2:

```bash
opkg update
opkg remove wpad-basic-mbedtls ath10k-firmware-qca988x-ct kmod-ath10k-ct
opkg install openvswitch wpad-mesh-wolfssl ath10k-firmware-qca988x kmod-ath10k
/etc/init.d/firewall disable
```

## 3. Configure the Switch

Run the commands from the root of this repository:

```bash
scp -O configs/router/switch/network root@192.168.1.1:/etc/config/network
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/router/switch/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 reboot
```

Move the cable to the WAN port and set your computer to `192.168.0.10` with netmask `255.255.255.0`. Then run:

```bash
ssh root@192.168.0.2 'sh /root/ovs-setup.sh'
```

## 4. Configure AP1 and AP2

For AP2, replace `ap1` with `ap2` and `192.168.0.3` with `192.168.0.4`.

Connect your computer to a LAN port of AP1 and set it back to DHCP. Then run:

```bash
scp -O configs/router/ap1/network root@192.168.1.1:/etc/config/network
scp -O configs/router/ap1/wireless root@192.168.1.1:/etc/config/wireless
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/router/ap1/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 reboot
```

Move the cable to the WAN port and use `192.168.0.10` as in section 3. Then run:

```bash
ssh root@192.168.0.3 'sh /root/ovs-setup.sh'
```

If SSH reports `REMOTE HOST IDENTIFICATION HAS CHANGED` on the next router, remove the old key:

```bash
ssh-keygen -R 192.168.1.1
```

## 5. Check the result

Run this on AP1. It should list ports 1 to 6.

```bash
ovs-ofctl -O OpenFlow13 show br2
```

## 6. Set up the controller

Follow the [controller manual](manual-controller.md).

## 7. Connect the cables

| Cable | Wi-Fi router |
| --- | --- |
| MikroTik to Switch, AP1, and AP2 | WAN |
| MikroTik to controller PC | Any port |
| Switch to AP1 | LAN 1 to LAN 1 |
| Switch to AP2 (connect in section 9) | LAN 2 to LAN 1 |
| Switch to laptop | LAN 3 |

## 8. Set the host addresses

| Host | Network | IP address | Netmask |
| --- | --- | --- | --- |
| IoT device | Wi-Fi `SCONN-IoT-03` | `192.168.0.150` | `255.255.255.0` |
| Laptop | Cable to the Switch | `192.168.0.100` | `255.255.255.0` |

## 9. Run the experiment

1. Start the controller from the root of this repository:

   ```bash
   source ~/ryu-env/bin/activate
   ryu-manager --observe-links ryu.app.gui_topology.gui_topology controller/sconn.py
   ```

2. Open `http://localhost:8080/` and wait until all three switches are linked.

3. On the IoT device, ping the laptop:

   ```bash
   ping 192.168.0.100
   ```

4. Connect the cable between the Switch and AP2. The topology becomes a ring.

   ![Ring topology](assets/ryu-ring.png)

5. Unplug the cable between the Switch and AP1. The ping stops, then resumes over the mesh link after about 10 seconds.

   ![Topology after the failure](assets/ryu-after-failure.png)

To repeat the experiment, stop the controller, unplug the cable between the Switch and AP2, reconnect the cable between the Switch and AP1, and start again from step 1.

> [!WARNING]
> Connect the cable between the Switch and AP2 only while the controller is running. Otherwise the ring causes a broadcast storm.

If two groups run the experiment in the same room, change the SSIDs and the mesh ID in one group's `wireless` files.
