# MikroTik RouterOS setup for the SCONN network.
# The router bridges all Ethernet ports and serves DHCP on 192.168.0.0/24.

/interface bridge add name=bridge1
/interface bridge port
add bridge=bridge1 interface=ether1
add bridge=bridge1 interface=ether2
add bridge=bridge1 interface=ether3
add bridge=bridge1 interface=ether4
add bridge=bridge1 interface=ether5

/ip address add address=192.168.0.1/24 interface=bridge1

/ip pool add name=pool0 ranges=192.168.0.151-192.168.0.200
/ip dhcp-server add name=dhcp1 interface=bridge1 address-pool=pool0
/ip dhcp-server network add address=192.168.0.0/24 gateway=192.168.0.1 dns-server=192.168.0.1
/ip dhcp-server enable dhcp1
