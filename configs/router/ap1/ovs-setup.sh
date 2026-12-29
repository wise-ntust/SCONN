#!/bin/sh
# OVS bridge setup for AP1 (dpid 2).

export PATH=$PATH:/usr/share/openvswitch/scripts
ovs-ctl start

ovs-vsctl --may-exist add-br br2
ovs-vsctl set bridge br2 other-config:datapath-id=0000000000000002
ovs-vsctl --may-exist add-port br2 eth0.22 -- set Interface eth0.22 ofport_request=1
ovs-vsctl --may-exist add-port br2 eth0.23 -- set Interface eth0.23 ofport_request=2
ovs-vsctl --may-exist add-port br2 eth0.24 -- set Interface eth0.24 ofport_request=3
ovs-vsctl --may-exist add-port br2 eth0.25 -- set Interface eth0.25 ofport_request=4
ovs-vsctl --may-exist add-port br2 phy1-ap0 -- set Interface phy1-ap0 ofport_request=5
ovs-vsctl --may-exist add-port br2 phy0-mesh0 -- set Interface phy0-mesh0 ofport_request=6
ovs-vsctl set bridge br2 protocols=OpenFlow10,OpenFlow13
ovs-vsctl set-controller br2 tcp:192.168.0.249:6653
