# Wi-Fi 路由器版手冊

[English](manual-router.md) | [繁體中文](manual-router.zh-TW.md)

設置三台 Archer C7 路由器，OpenWrt 版本為 23.05.4。請先看機身底部的貼紙，硬體版本必須是 `5.0`，刷入其他版本的映像檔可能讓設備無法開機。

![拓樸](assets/router/topology.png)

請先完成 [MikroTik 手冊](manual-mikrotik.zh-TW.md)。設置過程會關閉防火牆，Wi-Fi 也沒有加密，請在隔離的網路使用。

## 1. 刷入 OpenWrt

1. 開啟 [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org/)，選擇 **Archer C7 v5** 與版本 `23.05.4`，下載 **Factory** 映像檔。

2. 電腦接上 LAN 埠，開啟 `http://192.168.0.1`。

3. 進入「進階設定」>「系統工具」>「韌體升級」，上傳映像檔。過程中不可斷電。

## 2. 安裝套件

重新啟動後，WAN 埠接上外網，電腦從 LAN 埠登入：

```bash
ssh root@192.168.1.1
```

Switch 執行：

```bash
opkg update
opkg install openvswitch
/etc/init.d/firewall disable
```

AP1 與 AP2 執行：

```bash
opkg update
opkg remove wpad-basic-mbedtls ath10k-firmware-qca988x-ct kmod-ath10k-ct
opkg install openvswitch wpad-mesh-wolfssl ath10k-firmware-qca988x kmod-ath10k
/etc/init.d/firewall disable
```

## 3. 設定 Switch

在本專案根目錄執行：

```bash
scp -O configs/router/switch/network root@192.168.1.1:/etc/config/network
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/router/switch/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 reboot
```

網路線改接 WAN 埠，電腦改用 `192.168.0.10`，網路遮罩 `255.255.255.0`，再執行：

```bash
ssh root@192.168.0.2 'sh /root/ovs-setup.sh'
```

## 4. 設定 AP1 與 AP2

設定 AP2 時，將 `ap1` 換成 `ap2`，`192.168.0.3` 換成 `192.168.0.4`。

電腦接上 AP1 的 LAN 埠並改回 DHCP，再執行：

```bash
scp -O configs/router/ap1/network root@192.168.1.1:/etc/config/network
scp -O configs/router/ap1/wireless root@192.168.1.1:/etc/config/wireless
scp -O configs/rc.local root@192.168.1.1:/etc/rc.local
scp -O configs/router/ap1/ovs-setup.sh root@192.168.1.1:/root/
ssh root@192.168.1.1 reboot
```

依第 3 節改接 WAN 埠並使用 `192.168.0.10`，再執行：

```bash
ssh root@192.168.0.3 'sh /root/ovs-setup.sh'
```

設定下一台時，如果 SSH 顯示 `REMOTE HOST IDENTIFICATION HAS CHANGED`，清除舊金鑰：

```bash
ssh-keygen -R 192.168.1.1
```

## 5. 確認結果

在 AP1 執行，應列出埠 1 到 6：

```bash
ovs-ofctl -O OpenFlow13 show br2
```

## 6. 設置控制器

依照[控制器手冊](manual-controller.zh-TW.md)設置。

## 7. 接線

| 網路線 | Wi-Fi 路由器 |
| --- | --- |
| MikroTik 接 Switch、AP1、AP2 | WAN |
| MikroTik 接控制器電腦 | 任一埠 |
| Switch 接 AP1 | LAN 1 接 LAN 1 |
| Switch 接 AP2（第 9 節才接） | LAN 2 接 LAN 1 |
| Switch 接筆電 | LAN 3 |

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
