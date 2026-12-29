# Controller Manual

[English](manual-controller.md) | [繁體中文](manual-controller.zh-TW.md)

Tested with Ubuntu 22.04, Python 3.8.18, and Ryu 4.34. Finish sections 1 to 4 while the PC has Internet access.

## 1. Install Python 3.8

Ryu does not run on newer Python versions.

```bash
sudo apt-get update
sudo apt-get install -y build-essential git curl wget libssl-dev zlib1g-dev \
libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev
curl https://pyenv.run | bash
~/.pyenv/bin/pyenv install 3.8.18
~/.pyenv/versions/3.8.18/bin/python -m venv ~/ryu-env
```

## 2. Install Ryu

```bash
source ~/ryu-env/bin/activate
git clone https://github.com/osrg/ryu.git ~/ryu
cd ~/ryu
pip install -r tools/pip-requires
pip install .
```

## 3. Install the SCONN dependency

From the root of this repository:

```bash
pip install -r requirements.txt
```

## 4. Prepare the topology viewer

The viewer loads `d3.js` from the Internet. Save a local copy, because the SCONN network is offline:

```bash
cd ~/ryu-env/lib/python3.8/site-packages/ryu/app/gui_topology/html
wget https://cdnjs.cloudflare.com/ajax/libs/d3/3.5.17/d3.min.js -O d3.v3.min.js
sed -i 's#http://d3js.org/d3.v3.min.js#d3.v3.min.js#' index.html
```

## 5. Set the IP address

Connect the PC to the MikroTik and set a static address:

| Address | Netmask | Gateway |
| --- | --- | --- |
| `192.168.0.249` | `255.255.255.0` | `192.168.0.1` |
