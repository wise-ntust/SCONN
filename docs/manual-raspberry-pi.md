# Raspberry Pi Version Manual

[English](manual-raspberry-pi.md) | [繁體中文](manual-raspberry-pi.zh-TW.md)

Set up three Raspberry Pi 5 boards with OpenWrt 25.12.5.

![Topology](assets/raspberry-pi/topology.png)

| Node | USB Ethernet adapters | USB Wi-Fi adapter |
| --- | --- | --- |
| Switch | 3 | None |
| AP1 | 1 | 1 |
| AP2 | 1 | 1 |

The Ethernet adapters use the RTL8153 or AX88179 chip. The Wi-Fi adapter is the ASUS USB-AC51, because the built-in Wi-Fi does not support mesh mode.

Finish the [MikroTik manual](manual-mikrotik.md) first. The setup turns off the firewall and uses open Wi-Fi, so use it only on an isolated network.

## 1. Flash OpenWrt

Use the same image for all three boards.

1. Open the [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org/). Select **Raspberry Pi 5** and version `25.12.5`.

2. Under **Customize installed packages**, delete `wpad-basic-mbedtls` and add:

   ```text
   openvswitch wpad-mesh-wolfssl kmod-usb-net-rtl8152 kmod-usb-net-asix-ax88179 kmod-mt76x0u
   ```

3. Press **Request Build** and download **Factory (EXT4)**.

4. Write the image to the SD card with [Raspberry Pi Imager](https://www.raspberrypi.com/software/).

## 2. Connect the adapters

Plug in the adapters before turning on the board. The built-in port is `eth0`.

![USB port numbers](assets/raspberry-pi/usb-ports.png)

| Node | USB-1 | USB-2 | USB-3 |
| --- | --- | --- | --- |
| Switch | `eth1` | `eth2` | `eth3` |
| AP1, AP2 | `eth1` | | |

Plug the Wi-Fi adapter into any other port.

## 3. Configure the Switch

Connect your computer to `eth0` and keep it on DHCP. Run the commands from the root of this repository:

```bash
scp -O configs/raspberry-pi/switch/network root@192.168.1.1:/etc/config/network
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/raspberry-pi/switch/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 '/etc/init.d/firewall disable; reboot'
```

Set your computer to `192.168.0.10` with netmask `255.255.255.0`, then run:

```bash
ssh root@192.168.0.2 'sh /root/ovs-setup.sh'
```

## 4. Configure AP1 and AP2

For AP2, replace `ap1` with `ap2` and `192.168.0.3` with `192.168.0.4`.

1. Set your computer back to DHCP and connect it to `eth0`. Read the Wi-Fi paths of the board:

   ```bash
   ssh-keygen -R 192.168.1.1
   ssh root@192.168.1.1 'grep path /etc/config/wireless'
   ```

2. In `configs/raspberry-pi/ap1/wireless`, set the path with `mmc` for `radio0` and the path with `usb` for `radio1`.

3. Upload the files:

   ```bash
   scp -O configs/raspberry-pi/ap1/network root@192.168.1.1:/etc/config/network
   scp -O configs/raspberry-pi/ap1/wireless root@192.168.1.1:/etc/config/wireless
   scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
   scp -O configs/raspberry-pi/ap1/ovs-setup.sh root@192.168.1.1:/root/
   ssh root@192.168.1.1 '/etc/init.d/firewall disable; reboot'
   ```

4. Set your computer to `192.168.0.10` again, then run:

   ```bash
   ssh root@192.168.0.3 'sh /root/ovs-setup.sh'
   ```

## 5. Check the result

Run this on AP1. It should list ports 1, 5, and 6.

```bash
ovs-ofctl -O OpenFlow13 show br2
```

When AP2 is also running, this command on AP1 should show `ESTAB`:

```bash
iw dev $(ls /sys/class/net | grep mesh0) station dump | grep plink
```

## 6. Set up the controller

Follow the [controller manual](manual-controller.md).

## 7. Connect the cables

| Cable | Raspberry Pi |
| --- | --- |
| MikroTik to Switch, AP1, and AP2 | `eth0` |
| MikroTik to controller PC | Any port |
| Switch to AP1 | `eth1` to `eth1` |
| Switch to AP2 (connect in section 9) | `eth2` to `eth1` |
| Switch to laptop | `eth3` |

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
