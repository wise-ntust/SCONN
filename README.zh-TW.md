# SCONN：以 SDN 與雙頻無線 mesh 實現鏈路故障恢復

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.8](https://img.shields.io/badge/Python-3.8-3776AB?logo=python&logoColor=white)](https://www.python.org/downloads/release/python-3818/)
[![Ryu 4.34](https://img.shields.io/badge/Ryu-4.34-2E8B57)](https://github.com/osrg/ryu)
[![OpenFlow 1.3](https://img.shields.io/badge/OpenFlow-1.3-555555)](https://opennetworking.org/)
[![OpenWrt](https://img.shields.io/badge/OpenWrt-23.05%20%7C%2025.12-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/)

[English](README.md) | [繁體中文](README.zh-TW.md)

SCONN（Stay Connected）機制的實作：有線鏈路故障時，SDN 控制器將流量切換到兩台基地台之間的 5 GHz IEEE 802.11s mesh 鏈路。

## 下載程式

[下載最新的程式碼](https://github.com/wise-ntust/SCONN/releases/download/v1.0.0/SCONN-v1.0.0.zip)

## 專案說明

| 節點 | 角色 | IP 位址 |
| --- | --- | --- |
| MikroTik | 管理網段與 DHCP 伺服器 | `192.168.0.1` |
| Switch | OpenFlow 交換器，datapath ID 1 | `192.168.0.2` |
| AP1 | OpenFlow 交換器與基地台，datapath ID 2 | `192.168.0.3` |
| AP2 | OpenFlow 交換器與基地台，datapath ID 3 | `192.168.0.4` |
| 控制器 | Ryu 與 `sconn.py` | `192.168.0.249` |
| IoT 裝置 | AP1 的 Wi-Fi 終端 | `192.168.0.150` |
| 筆電 | Switch 的有線主機 | `192.168.0.100` |

> [!NOTE]
> 本專案是 [SCONN 論文](https://ieeexplore.ieee.org/document/8690787)（IEEE VTC2018-Fall）[1] 的 2025 年 rebuild 版本。論文的部分功能已停用，實驗結果可能與論文不同。

## 功能

- 探索有線與 mesh 鏈路的拓樸
- 沿生成樹泛洪，避免廣播風暴
- 有線鏈路故障後，自動經由 mesh 鏈路恢復連線

## 選擇版本

兩個版本的控制器、IP 位址與實驗步驟相同。點選版本即可開啟手冊。

| [Raspberry Pi 版](docs/manual-raspberry-pi.zh-TW.md) | [Wi-Fi 路由器版](docs/manual-router.zh-TW.md) |
| :---: | :---: |
| [![Raspberry Pi 版拓樸](docs/assets/raspberry-pi/topology.png)](docs/manual-raspberry-pi.zh-TW.md) | [![Wi-Fi 路由器版拓樸](docs/assets/router/topology.png)](docs/manual-router.zh-TW.md) |
| Raspberry Pi 5 與 USB 網卡 3 組 | Archer C7 v5 3 台 |
| OpenWrt 25.12.5 | OpenWrt 23.05.4 |

兩個版本都需要：

- MikroTik hEX（E50UG）1 台
- 控制器電腦 1 台，Ubuntu 22.04
- Wi-Fi 裝置 1 台與筆電 1 台

## 倉庫結構

```text
.
├── controller/sconn.py     # Ryu 應用程式
├── configs/
│   ├── mikrotik/           # 閘道
│   ├── raspberry-pi/       # Raspberry Pi 5 版的 Switch、AP1、AP2
│   ├── router/             # Wi-Fi 路由器版的 Switch、AP1、AP2
│   └── rc.local            # 開機時啟動 Open vSwitch
├── docs/                   # 設置手冊
├── LICENSE
└── requirements.txt
```

## 貢獻

歡迎開 Issue 或 Pull Request。請註明硬體、軟體版本，以及實際執行的指令。

## 貢獻者

<a href="https://github.com/hhh1715"><img src="https://images.weserv.nl/?url=avatars.githubusercontent.com/u/91541682&w=128&h=128&fit=cover&mask=circle&output=png" width="64" alt="hhh1715"></a>
<a href="https://github.com/JJin24"><img src="https://images.weserv.nl/?url=avatars.githubusercontent.com/u/83129623&w=128&h=128&fit=cover&mask=circle&output=png" width="64" alt="JJin24"></a>

## 致謝

1. SCONN 由黃琴雅、鍾旺偉與劉治硯提出。
2. 謝謝黃琴雅、許應詰、利晉霆、白廷謙、黃騰加與所有 WISE Lab 成員對本專案的貢獻，讓專案得以順利完成。

![WISE Lab logo](docs/assets/wise-lab-logo.png)

## 參考文獻

[1] C.-Y. Huang, W.-W. Chung, and C.-Y. Liu, "[SCONN: Design and implement dual-band wireless networking assisted fault tolerant data transmission in intelligent buildings](https://ieeexplore.ieee.org/document/8690787)," in *Proc. IEEE 88th Veh. Technol. Conf. (VTC-Fall)*, Chicago, IL, USA, Aug. 2018, pp. 1–5, doi: 10.1109/VTCFall.2018.8690787.

## 授權

本專案使用 [MIT License](LICENSE)。
