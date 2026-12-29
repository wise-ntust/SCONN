# 控制器手冊

[English](manual-controller.md) | [繁體中文](manual-controller.zh-TW.md)

測試環境為 Ubuntu 22.04、Python 3.8.18 與 Ryu 4.34。第 1 到 4 節需要連上網際網路。

## 1. 安裝 Python 3.8

Ryu 無法在較新的 Python 版本執行。

```bash
sudo apt-get update
sudo apt-get install -y build-essential git curl wget libssl-dev zlib1g-dev \
libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev
curl https://pyenv.run | bash
~/.pyenv/bin/pyenv install 3.8.18
~/.pyenv/versions/3.8.18/bin/python -m venv ~/ryu-env
```

## 2. 安裝 Ryu

```bash
source ~/ryu-env/bin/activate
git clone https://github.com/osrg/ryu.git ~/ryu
cd ~/ryu
pip install -r tools/pip-requires
pip install .
```

## 3. 安裝 SCONN 的相依套件

在本專案根目錄執行：

```bash
pip install -r requirements.txt
```

## 4. 準備拓樸檢視器

檢視器會從網路載入 `d3.js`。SCONN 網路沒有外網，需要先存一份到本機：

```bash
cd ~/ryu-env/lib/python3.8/site-packages/ryu/app/gui_topology/html
wget https://cdnjs.cloudflare.com/ajax/libs/d3/3.5.17/d3.min.js -O d3.v3.min.js
sed -i 's#http://d3js.org/d3.v3.min.js#d3.v3.min.js#' index.html
```

## 5. 設定 IP 位址

電腦接上 MikroTik，設定靜態位址：

| 位址 | 網路遮罩 | 閘道 |
| --- | --- | --- |
| `192.168.0.249` | `255.255.255.0` | `192.168.0.1` |
