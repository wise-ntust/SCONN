#!/bin/sh
# OVS bridge setup for AP1 (dpid 2).

export PATH=$PATH:/usr/share/openvswitch/scripts
ovs-ctl start

# The phy number depends on the order in which the drivers load
ap_if=$(ls /sys/class/net | grep -- '-ap0$')
mesh_if=$(ls /sys/class/net | grep -- '-mesh0$')
if [ -z "$ap_if" ] || [ -z "$mesh_if" ]; then
	echo "Wi-Fi interface missing: ap='$ap_if' mesh='$mesh_if'" >&2
	exit 1
fi

ovs-vsctl --may-exist add-br br2
ovs-vsctl set bridge br2 other-config:datapath-id=0000000000000002
ovs-vsctl set bridge br2 protocols=OpenFlow10,OpenFlow13
ovs-vsctl --may-exist add-port br2 eth1 -- set Interface eth1 ofport_request=1
ovs-vsctl --may-exist add-port br2 "$ap_if" -- set Interface "$ap_if" ofport_request=5
ovs-vsctl --may-exist add-port br2 "$mesh_if" -- set Interface "$mesh_if" ofport_request=6
ovs-vsctl set-controller br2 tcp:192.168.0.249:6653
