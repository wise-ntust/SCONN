#!/bin/sh
# OVS bridge setup for AP2 (dpid 3).

export PATH=$PATH:/usr/share/openvswitch/scripts
ovs-ctl start

ovs-vsctl --may-exist add-br br3
ovs-vsctl set bridge br3 other-config:datapath-id=0000000000000003
ovs-vsctl --may-exist add-port br3 eth0.32 -- set Interface eth0.32 ofport_request=1
ovs-vsctl --may-exist add-port br3 eth0.33 -- set Interface eth0.33 ofport_request=2
ovs-vsctl --may-exist add-port br3 eth0.34 -- set Interface eth0.34 ofport_request=3
ovs-vsctl --may-exist add-port br3 eth0.35 -- set Interface eth0.35 ofport_request=4
ovs-vsctl --may-exist add-port br3 phy1-ap0 -- set Interface phy1-ap0 ofport_request=5
ovs-vsctl --may-exist add-port br3 phy0-mesh0 -- set Interface phy0-mesh0 ofport_request=6
ovs-vsctl set bridge br3 protocols=OpenFlow10,OpenFlow13
ovs-vsctl set-controller br3 tcp:192.168.0.249:6653
