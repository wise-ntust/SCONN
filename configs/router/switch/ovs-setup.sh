#!/bin/sh
# OVS bridge setup for the Switch node (dpid 1).

export PATH=$PATH:/usr/share/openvswitch/scripts
ovs-ctl start

ovs-vsctl --may-exist add-br br1
ovs-vsctl set bridge br1 other-config:datapath-id=0000000000000001
ovs-vsctl set bridge br1 protocols=OpenFlow10,OpenFlow13
ovs-vsctl --may-exist add-port br1 eth0.12 -- set Interface eth0.12 ofport_request=1
ovs-vsctl --may-exist add-port br1 eth0.13 -- set Interface eth0.13 ofport_request=2
ovs-vsctl --may-exist add-port br1 eth0.14 -- set Interface eth0.14 ofport_request=3
ovs-vsctl --may-exist add-port br1 eth0.15 -- set Interface eth0.15 ofport_request=4
ovs-vsctl set-controller br1 tcp:192.168.0.249:6653
