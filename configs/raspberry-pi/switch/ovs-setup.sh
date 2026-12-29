#!/bin/sh
# OVS bridge setup for the Switch node (dpid 1).

export PATH=$PATH:/usr/share/openvswitch/scripts
ovs-ctl start

ovs-vsctl --may-exist add-br br1
ovs-vsctl set bridge br1 other-config:datapath-id=0000000000000001
ovs-vsctl set bridge br1 protocols=OpenFlow10,OpenFlow13
ovs-vsctl --may-exist add-port br1 eth1 -- set Interface eth1 ofport_request=1
ovs-vsctl --may-exist add-port br1 eth2 -- set Interface eth2 ofport_request=2
ovs-vsctl --may-exist add-port br1 eth3 -- set Interface eth3 ofport_request=3
ovs-vsctl set-controller br1 tcp:192.168.0.249:6653
