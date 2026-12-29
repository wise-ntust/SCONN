# Raspberry Pi 版手冊

[English](manual-raspberry-pi.md) | [繁體中文](manual-raspberry-pi.zh-TW.md)

設置三台 Raspberry Pi 5，OpenWrt 版本為 25.12.5。

![拓樸](assets/raspberry-pi/topology.png)

| 節點 | USB 乙太網路卡 | USB Wi-Fi 網卡 |
| --- | --- | --- |
| Switch | 3 | 無 |
| AP1 | 1 | 1 |
| AP2 | 1 | 1 |

乙太網路卡使用 RTL8153 或 AX88179 晶片。內建 Wi-Fi 不支援 mesh 模式，因此使用 ASUS USB-AC51 網卡。

請先完成 [MikroTik 手冊](manual-mikrotik.zh-TW.md)。設置過程會關閉防火牆，Wi-Fi 也沒有加密，請在隔離的網路使用。

## 1. 刷入 OpenWrt

三台使用同一個映像檔。

1. 開啟 [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org/)，選擇 **Raspberry Pi 5** 與版本 `25.12.5`。

2. 在 **Customize installed packages** 刪除 `wpad-basic-mbedtls`，並加入：

   ```text
   openvswitch wpad-mesh-wolfssl kmod-usb-net-rtl8152 kmod-usb-net-asix-ax88179 kmod-mt76x0u
   ```

3. 按 **Request Build**，下載 **Factory (EXT4)**。

4. 用 [Raspberry Pi Imager](https://www.raspberrypi.com/software/) 將映像檔寫入 SD 卡。

## 2. 連接網卡

開機前先插好網卡。內建的網路埠是 `eth0`。

![USB 埠編號](assets/raspberry-pi/usb-ports.png)

| 節點 | USB-1 | USB-2 | USB-3 |
| --- | --- | --- | --- |
| Switch | `eth1` | `eth2` | `eth3` |
| AP1、AP2 | `eth1` | | |

Wi-Fi 網卡插在其他任一埠。

## 3. 設定 Switch

電腦接上 `eth0`，維持 DHCP。在本專案根目錄執行：

```bash
scp -O configs/raspberry-pi/switch/network root@192.168.1.1:/etc/config/network
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/raspberry-pi/switch/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 '/etc/init.d/firewall disable; reboot'
```

電腦改用 `192.168.0.10`，網路遮罩 `255.255.255.0`，再執行：

```bash
ssh root@192.168.0.2 'sh /root/ovs-setup.sh'
```

## 4. 設定 AP1 與 AP2

設定 AP2 時，將 `ap1` 換成 `ap2`，`192.168.0.3` 換成 `192.168.0.4`。

1. 電腦改回 DHCP，接上 `eth0`，讀取這台的 Wi-Fi 路徑：

   ```bash
   ssh-keygen -R 192.168.1.1
   ssh root@192.168.1.1 'grep path /etc/config/wireless'
   ```

2. 編輯 `configs/raspberry-pi/ap1/wireless`，`radio0` 填入含有 `mmc` 的路徑，`radio1` 填入含有 `usb` 的路徑。

3. 上傳檔案：

   ```bash
   scp -O configs/raspberry-pi/ap1/network root@192.168.1.1:/etc/config/network
   scp -O configs/raspberry-pi/ap1/wireless root@192.168.1.1:/etc/config/wireless
   scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
   scp -O configs/raspberry-pi/ap1/ovs-setup.sh root@192.168.1.1:/root/
   ssh root@192.168.1.1 '/etc/init.d/firewall disable; reboot'
   ```

4. 電腦再次改用 `192.168.0.10`，執行：

   ```bash
   ssh root@192.168.0.3 'sh /root/ovs-setup.sh'
   ```

## 5. 確認結果

在 AP1 執行，應列出埠 1、5 與 6：

```bash
ovs-ofctl -O OpenFlow13 show br2
```

AP2 也啟動後，在 AP1 執行，應顯示 `ESTAB`：

```bash
iw dev $(ls /sys/class/net | grep mesh0) station dump | grep plink
```

## 6. 設置控制器

依照[控制器手冊](manual-controller.zh-TW.md)設置。

## 7. 接線

| 網路線 | Raspberry Pi |
| --- | --- |
| MikroTik 接 Switch、AP1、AP2 | `eth0` |
| MikroTik 接控制器電腦 | 任一埠 |
| Switch 接 AP1 | `eth1` 接 `eth1` |
| Switch 接 AP2（第 9 節才接） | `eth2` 接 `eth1` |
| Switch 接筆電 | `eth3` |

## 8. 設定主機位址

| 主機 | 網路 | IP 位址 | 網路遮罩 |
| --- | --- | --- | --- |
| IoT 裝置 | Wi-Fi `SCONN-IoT-03` | `192.168.0.150` | `255.255.255.0` |
| 筆電 | 網路線接 Switch | `192.168.0.100` | `255.255.255.0` |

## 9. 執行實驗

1. 在本專案根目錄啟動控制器：

   ```bash
   source ~/ryu-env/bin/activate
   ryu-manager --observe-links ryu.app.gui_topology.gui_topology controller/sconn.py
   ```

2. 開啟 `http://localhost:8080/`，等三台交換器都連上。

3. 在 IoT 裝置上 ping 筆電：

   ```bash
   ping 192.168.0.100
   ```

4. 接上 Switch 與 AP2 之間的網路線，拓樸變成環狀。

   ![環狀拓樸](assets/ryu-ring.png)

5. 拔掉 Switch 與 AP1 之間的網路線。ping 中斷約 10 秒後，會經由 mesh 鏈路恢復。

   ![鏈路故障後的拓樸](assets/ryu-after-failure.png)

重複實驗時，先停止控制器，拔掉 Switch 與 AP2 之間的網路線，接回 Switch 與 AP1 之間的網路線，再從第 1 步開始。

> [!WARNING]
> 控制器執行時才能接上 Switch 與 AP2 之間的網路線，否則環狀拓樸會產生廣播風暴。

同一個空間有兩組進行實驗時，請修改其中一組 `wireless` 檔案的 SSID 與 mesh ID。
