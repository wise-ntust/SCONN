# SCONN: SDN-Based Link-Failure Recovery over a Dual-Band Wireless Mesh

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.8](https://img.shields.io/badge/Python-3.8-3776AB?logo=python&logoColor=white)](https://www.python.org/downloads/release/python-3818/)
[![Ryu 4.34](https://img.shields.io/badge/Ryu-4.34-2E8B57)](https://github.com/osrg/ryu)
[![OpenFlow 1.3](https://img.shields.io/badge/OpenFlow-1.3-555555)](https://opennetworking.org/)
[![OpenWrt](https://img.shields.io/badge/OpenWrt-23.05%20%7C%2025.12-00B5E2?logo=openwrt&logoColor=white)](https://openwrt.org/)

[English](README.md) | [繁體中文](README.zh-TW.md)

An implementation of the SCONN (Stay Connected) mechanism: when a wired link fails, the SDN controller moves the traffic to a 5 GHz IEEE 802.11s mesh link between two access points.

## Download

[Download the latest code](https://github.com/wise-ntust/SCONN/releases/download/v1.0.0/SCONN-v1.0.0.zip)

## Overview

| Node | Role | IP address |
| --- | --- | --- |
| MikroTik | Management LAN and DHCP server | `192.168.0.1` |
| Switch | OpenFlow switch, datapath ID 1 | `192.168.0.2` |
| AP1 | OpenFlow switch and access point, datapath ID 2 | `192.168.0.3` |
| AP2 | OpenFlow switch and access point, datapath ID 3 | `192.168.0.4` |
| Controller | Ryu with `sconn.py` | `192.168.0.249` |
| IoT device | Wi-Fi client of AP1 | `192.168.0.150` |
| Laptop | Wired host of the Switch | `192.168.0.100` |

> [!NOTE]
> This is the 2025 rebuild of the [SCONN paper](https://ieeexplore.ieee.org/document/8690787) (IEEE VTC2018-Fall) [1]. Some functions of the paper are disabled, and the results may differ from the paper.

## Features

- Topology discovery of wired and mesh links
- Flooding along a spanning tree to avoid broadcast storms
- Automatic recovery over the mesh link after a wired link fails

## Choose a version

Both versions use the same controller, IP addresses, and experiment. Click a version to open its manual.

| [Raspberry Pi version](docs/manual-raspberry-pi.md) | [Wi-Fi router version](docs/manual-router.md) |
| :---: | :---: |
| [![Raspberry Pi topology](docs/assets/raspberry-pi/topology.png)](docs/manual-raspberry-pi.md) | [![Wi-Fi router topology](docs/assets/router/topology.png)](docs/manual-router.md) |
| 3 × Raspberry Pi 5 with USB adapters | 3 × Archer C7 v5 |
| OpenWrt 25.12.5 | OpenWrt 23.05.4 |

Both versions also need:

- 1 × MikroTik hEX (E50UG)
- 1 × controller PC with Ubuntu 22.04
- 1 × Wi-Fi device and 1 × laptop

## Repository structure

```text
.
├── controller/sconn.py     # Ryu application
├── configs/
│   ├── mikrotik/           # Gateway
│   ├── raspberry-pi/       # Switch, AP1, AP2 on Raspberry Pi 5
│   ├── router/             # Switch, AP1, AP2 on Wi-Fi routers
│   └── rc.local            # Starts Open vSwitch on boot
├── docs/                   # Setup manuals
├── LICENSE
└── requirements.txt
```

## Contributing

Issues and pull requests are welcome. Please describe your hardware, software versions, and the commands you ran.

## Contributors

<a href="https://github.com/hhh1715"><img src="https://images.weserv.nl/?url=avatars.githubusercontent.com/u/91541682&w=128&h=128&fit=cover&mask=circle&output=png" width="64" alt="hhh1715"></a>
<a href="https://github.com/JJin24"><img src="https://images.weserv.nl/?url=avatars.githubusercontent.com/u/83129623&w=128&h=128&fit=cover&mask=circle&output=png" width="64" alt="JJin24"></a>

## Acknowledgements

1. SCONN was proposed by Chin-Ya Huang, Wang-Wei Chung, and Chih-Yan Liu.
2. We would like to thank Chin-Ya Huang, Ying-Chieh Hsu, Jin-Ting Li, Ting-Qian Bai, Teng-Chia Huang and all WISE Lab members for their contributions to making this project happen.

![WISE Lab logo](docs/assets/wise-lab-logo.png)

## References

[1] C.-Y. Huang, W.-W. Chung, and C.-Y. Liu, "[SCONN: Design and implement dual-band wireless networking assisted fault tolerant data transmission in intelligent buildings](https://ieeexplore.ieee.org/document/8690787)," in *Proc. IEEE 88th Veh. Technol. Conf. (VTC-Fall)*, Chicago, IL, USA, Aug. 2018, pp. 1–5, doi: 10.1109/VTCFall.2018.8690787.

## License

This project is licensed under the [MIT License](LICENSE).
