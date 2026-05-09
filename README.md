# VLAN Segmentation Lab

![Cisco IOS](https://img.shields.io/badge/Cisco_IOS-15.x%2F16.x-1BA0D7?style=flat-square&logo=cisco&logoColor=white)
![PNETLab](https://img.shields.io/badge/PNETLab-Simulation-00ADEF?style=flat-square)
![Packet Tracer](https://img.shields.io/badge/Packet_Tracer-8.x-1BA0D7?style=flat-square&logo=cisco&logoColor=white)
![Protocols](https://img.shields.io/badge/Features-VLAN%20%7C%20Trunk%20%7C%20STP%20%7C%20Inter--VLAN-brightgreen?style=flat-square)
![Status](https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square)

A hands-on VLAN segmentation lab using Cisco IOS switches simulated in PNETLab and Cisco Packet Tracer. Covers VLAN creation, access and trunk port configuration, inter-VLAN routing via Router-on-a-Stick and Layer 3 switching, Spanning Tree Protocol (STP), and port security — reflecting real-world enterprise LAN segmentation practices.

---

## Table of Contents

- [Overview](#overview)
- [Objectives](#objectives)
- [Technologies Used](#technologies-used)
- [Lab Topology](#lab-topology)
- [VLAN Design](#vlan-design)
- [Prerequisites](#prerequisites)
- [Lab Modules](#lab-modules)
  - [Module 1 — VLAN Creation and Access Ports](#module-1--vlan-creation-and-access-ports)
  - [Module 2 — Trunk Links](#module-2--trunk-links)
  - [Module 3 — Inter-VLAN Routing (Router-on-a-Stick)](#module-3--inter-vlan-routing-router-on-a-stick)
  - [Module 4 — Inter-VLAN Routing (Layer 3 Switch)](#module-4--inter-vlan-routing-layer-3-switch)
  - [Module 5 — Spanning Tree Protocol](#module-5--spanning-tree-protocol)
  - [Module 6 — Port Security](#module-6--port-security)
- [Verification Commands](#verification-commands)
- [Troubleshooting Notes](#troubleshooting-notes)
- [Screenshots](#screenshots)
- [Future Improvements](#future-improvements)

---

## Overview

This lab builds a segmented enterprise LAN using VLANs to isolate traffic between departments. The network is divided into four VLANs — Management, Staff, Servers, and Guest — each with its own IP subnet. Two access layer switches connect end devices, a distribution switch handles inter-VLAN routing, and a router provides the Router-on-a-Stick alternative.

The lab progresses from basic VLAN creation through to redundancy (STP) and access control (port security).

---

## Objectives

- Create and name VLANs on Cisco IOS switches
- Configure access ports for end-device connectivity
- Configure 802.1Q trunk links between switches
- Implement inter-VLAN routing using Router-on-a-Stick (subinterfaces)
- Implement inter-VLAN routing using a Layer 3 switch (SVIs)
- Understand and verify STP root bridge election and port roles
- Configure port security to restrict unauthorized MAC addresses
- Verify end-to-end connectivity across VLANs

---

## Technologies Used

| Component | Version | Purpose |
|---|---|---|
| PNETLab | Community Edition | Multi-device simulation |
| Cisco Packet Tracer | 8.x | Alternative simulation |
| Cisco IOS (Switch) | 15.x | Access and distribution layer switches |
| Cisco IOSv (Router) | 15.x | Router-on-a-Stick gateway |
| 802.1Q | — | VLAN tagging standard |
| STP / RSTP | — | Loop prevention |
| VTP | v2 (optional) | VLAN database synchronization |

---

## Lab Topology

```
                        Internet / Uplink
                               │
                        ┌──────┴──────┐
                        │   Router    │
                        │  R1 (RoaS) │
                        │ 10.x.x.1   │
                        └──────┬──────┘
                               │ Trunk (802.1Q)
                               │ Gi0/0
                        ┌──────┴──────────────────┐
                        │   Distribution Switch   │
                        │       SW-DIST           │
                        │   (L3 Switch / SVIs)    │
                        └────┬──────────┬──────────┘
                             │ Trunk    │ Trunk
                    Gi0/1    │          │ Gi0/2
              ┌──────────────┘          └──────────────┐
              │                                        │
       ┌──────┴──────┐                         ┌──────┴──────┐
       │  Access SW  │                         │  Access SW  │
       │   SW-ACC1   │                         │   SW-ACC2   │
       └─────────────┘                         └─────────────┘
        │  │  │  │                              │  │  │  │
       Fa  Fa  Fa Fa                           Fa  Fa  Fa Fa
       │   │   │  │                            │   │   │  │
      PC1 PC2 PC3 PC4                         PC5 PC6 PC7 PC8
      V10 V20 V30 V40                         V10 V20 V30 V40


Port assignments — SW-ACC1:
  Fa0/1  → PC1  (VLAN 10 — Management)
  Fa0/2  → PC2  (VLAN 20 — Staff)
  Fa0/3  → PC3  (VLAN 30 — Servers)
  Fa0/4  → PC4  (VLAN 40 — Guest)
  Gi0/1  → SW-DIST (Trunk)

Port assignments — SW-ACC2:
  Fa0/1  → PC5  (VLAN 10 — Management)
  Fa0/2  → PC6  (VLAN 20 — Staff)
  Fa0/3  → PC7  (VLAN 30 — Servers)
  Fa0/4  → PC8  (VLAN 40 — Guest)
  Gi0/1  → SW-DIST (Trunk)
```

---

## VLAN Design

| VLAN ID | Name | Subnet | Gateway | Description |
|---|---|---|---|---|
| 10 | Management | 192.168.10.0/24 | 192.168.10.1 | Network admin, switches, APs |
| 20 | Staff | 192.168.20.0/24 | 192.168.20.1 | Office workstations, staff laptops |
| 30 | Servers | 192.168.30.0/24 | 192.168.30.1 | Internal servers, NAS, services |
| 40 | Guest | 192.168.40.0/24 | 192.168.40.1 | Guest WiFi, IoT devices |
| 99 | Native | — | — | Native VLAN for trunk links (untagged) |

**Security intent:**
- VLAN 40 (Guest) has internet access only — no routing to VLAN 30 (Servers)
- VLAN 10 (Management) restricted to network admin hosts
- VLAN 30 (Servers) accessible from VLAN 20 (Staff) only

---

## Prerequisites

- PNETLab with Cisco IOSvL2 (switch) and IOSv (router) images
- Or Cisco Packet Tracer 8.x (simpler alternative)
- Understanding of: subnetting, OSI Layer 2/3, basic Cisco IOS CLI
- Putty or any Telnet/SSH client for console access

**Devices used:**

| Device | Type | Role |
|---|---|---|
| R1 | Cisco IOSv Router | Router-on-a-Stick (Module 3) |
| SW-DIST | Cisco IOSvL2 (3560/3750) | L3 Distribution Switch (Module 4) |
| SW-ACC1 | Cisco IOSvL2 (2960) | Access Layer Switch 1 |
| SW-ACC2 | Cisco IOSvL2 (2960) | Access Layer Switch 2 |

---

## Lab Modules

### Module 1 — VLAN Creation and Access Ports

**Objective:** Create VLANs on all switches and assign ports to correct VLANs.

**Use configs from:** `configs/switches/SW-ACC1.txt` and `SW-ACC2.txt`

**Create VLANs (run on all switches):**

```
SW-ACC1(config)# vlan 10
SW-ACC1(config-vlan)# name Management
SW-ACC1(config-vlan)# exit

SW-ACC1(config)# vlan 20
SW-ACC1(config-vlan)# name Staff

SW-ACC1(config)# vlan 30
SW-ACC1(config-vlan)# name Servers

SW-ACC1(config)# vlan 40
SW-ACC1(config-vlan)# name Guest
```

**Configure access ports:**

```
SW-ACC1(config)# interface FastEthernet0/1
SW-ACC1(config-if)# switchport mode access
SW-ACC1(config-if)# switchport access vlan 10
SW-ACC1(config-if)# spanning-tree portfast

SW-ACC1(config)# interface FastEthernet0/2
SW-ACC1(config-if)# switchport mode access
SW-ACC1(config-if)# switchport access vlan 20
SW-ACC1(config-if)# spanning-tree portfast
```

**Verify:**

```
SW-ACC1# show vlan brief
SW-ACC1# show interfaces FastEthernet0/1 switchport
```

---

### Module 2 — Trunk Links

**Objective:** Configure 802.1Q trunk links between access switches and the distribution switch.

**Configure trunk on SW-ACC1 uplink:**

```
SW-ACC1(config)# interface GigabitEthernet0/1
SW-ACC1(config-if)# switchport trunk encapsulation dot1q
SW-ACC1(config-if)# switchport mode trunk
SW-ACC1(config-if)# switchport trunk native vlan 99
SW-ACC1(config-if)# switchport trunk allowed vlan 10,20,30,40,99
SW-ACC1(config-if)# no shutdown
```

**Verify:**

```
SW-ACC1# show interfaces GigabitEthernet0/1 trunk
SW-ACC1# show interfaces trunk
```

**Expected output:**

```
Port        Mode         Encapsulation  Status        Native vlan
Gi0/1       on           802.1q         trunking      99

Port        Vlans allowed on trunk
Gi0/1       10,20,30,40,99

Port        Vlans in spanning tree forwarding state and not pruned
Gi0/1       10,20,30,40,99
```

---

### Module 3 — Inter-VLAN Routing (Router-on-a-Stick)

**Objective:** Use a router with subinterfaces to route traffic between VLANs.

**Use config from:** `configs/router/R1-roas.txt`

**Physical setup:** R1's Gi0/0 connected to SW-DIST Gi0/0 via trunk link.

**R1 subinterface configuration:**

```
R1(config)# interface GigabitEthernet0/0
R1(config-if)# no shutdown

R1(config)# interface GigabitEthernet0/0.10
R1(config-subif)# encapsulation dot1Q 10
R1(config-subif)# ip address 192.168.10.1 255.255.255.0
R1(config-subif)# description Gateway-VLAN10-Management

R1(config)# interface GigabitEthernet0/0.20
R1(config-subif)# encapsulation dot1Q 20
R1(config-subif)# ip address 192.168.20.1 255.255.255.0
R1(config-subif)# description Gateway-VLAN20-Staff

R1(config)# interface GigabitEthernet0/0.30
R1(config-subif)# encapsulation dot1Q 30
R1(config-subif)# ip address 192.168.30.1 255.255.255.0
R1(config-subif)# description Gateway-VLAN30-Servers

R1(config)# interface GigabitEthernet0/0.40
R1(config-subif)# encapsulation dot1Q 40
R1(config-subif)# ip address 192.168.40.1 255.255.255.0
R1(config-subif)# description Gateway-VLAN40-Guest

R1(config)# interface GigabitEthernet0/0.99
R1(config-subif)# encapsulation dot1Q 99 native
R1(config-subif)# description Native-VLAN
```

**Verify:**

```
R1# show ip interface brief
R1# show ip route connected
R1# ping 192.168.20.10 source GigabitEthernet0/0.10
```

---

### Module 4 — Inter-VLAN Routing (Layer 3 Switch)

**Objective:** Replace Router-on-a-Stick with Switched Virtual Interfaces (SVIs) on the distribution switch — the preferred enterprise method.

**Use config from:** `configs/l3-switch/SW-DIST-l3.txt`

**Enable IP routing on the L3 switch:**

```
SW-DIST(config)# ip routing
```

**Create SVIs (one per VLAN):**

```
SW-DIST(config)# interface Vlan10
SW-DIST(config-if)# ip address 192.168.10.1 255.255.255.0
SW-DIST(config-if)# description SVI-Management
SW-DIST(config-if)# no shutdown

SW-DIST(config)# interface Vlan20
SW-DIST(config-if)# ip address 192.168.20.1 255.255.255.0
SW-DIST(config-if)# description SVI-Staff
SW-DIST(config-if)# no shutdown

SW-DIST(config)# interface Vlan30
SW-DIST(config-if)# ip address 192.168.30.1 255.255.255.0
SW-DIST(config-if)# description SVI-Servers
SW-DIST(config-if)# no shutdown

SW-DIST(config)# interface Vlan40
SW-DIST(config-if)# ip address 192.168.40.1 255.255.255.0
SW-DIST(config-if)# description SVI-Guest
SW-DIST(config-if)# no shutdown
```

**Verify:**

```
SW-DIST# show ip route
SW-DIST# show interfaces vlan 10
SW-DIST# show ip interface brief | include Vlan
ping 192.168.30.10 source Vlan20
```

**Expected:** Routing table shows `C` (connected) for each VLAN subnet. Cross-VLAN ping works.

---

### Module 5 — Spanning Tree Protocol

**Objective:** Understand STP port roles and manipulate root bridge election.

**Verify current STP state:**

```
SW-DIST# show spanning-tree vlan 10
SW-ACC1# show spanning-tree vlan 10
```

**Manually set SW-DIST as root bridge (all VLANs):**

```
SW-DIST(config)# spanning-tree vlan 10,20,30,40 priority 4096
! or use the macro:
SW-DIST(config)# spanning-tree vlan 10,20,30,40 root primary
```

**Set SW-ACC1 as secondary root:**

```
SW-ACC1(config)# spanning-tree vlan 10,20,30,40 root secondary
```

**Enable RSTP (Rapid STP) — faster convergence:**

```
SW-DIST(config)# spanning-tree mode rapid-pvst
SW-ACC1(config)# spanning-tree mode rapid-pvst
SW-ACC2(config)# spanning-tree mode rapid-pvst
```

**Enable PortFast and BPDU Guard on access ports (prevents accidental loops):**

```
SW-ACC1(config)# interface range FastEthernet0/1 - 4
SW-ACC1(config-if-range)# spanning-tree portfast
SW-ACC1(config-if-range)# spanning-tree bpduguard enable
```

**Verify:**

```
SW-DIST# show spanning-tree vlan 10 detail
SW-ACC1# show spanning-tree vlan 10
! Confirm SW-DIST is Root Bridge (This bridge is the root)
! Confirm access ports are in PortFast mode
```

---

### Module 6 — Port Security

**Objective:** Restrict each access port to a single MAC address.

**Static MAC binding:**

```
SW-ACC1(config)# interface FastEthernet0/1
SW-ACC1(config-if)# switchport port-security
SW-ACC1(config-if)# switchport port-security maximum 1
SW-ACC1(config-if)# switchport port-security mac-address sticky
SW-ACC1(config-if)# switchport port-security violation restrict
```

**Violation modes:**

| Mode | Action | Port State |
|---|---|---|
| `protect` | Drop frames, no log | Stays up |
| `restrict` | Drop frames + SNMP trap | Stays up |
| `shutdown` | Err-disable port (default) | Goes down |

**Verify:**

```
SW-ACC1# show port-security
SW-ACC1# show port-security interface FastEthernet0/1
SW-ACC1# show port-security address
```

**Recover an err-disabled port:**

```
SW-ACC1(config)# interface FastEthernet0/1
SW-ACC1(config-if)# shutdown
SW-ACC1(config-if)# no shutdown
```

---

## Verification Commands

### VLAN

```
show vlan brief
show vlan id 20
show interfaces FastEthernet0/1 switchport
show mac address-table
show mac address-table vlan 20
```

### Trunk

```
show interfaces trunk
show interfaces GigabitEthernet0/1 trunk
show interfaces GigabitEthernet0/1 switchport
```

### Inter-VLAN Routing

```
! On Router (RoaS)
show ip interface brief
show ip route connected

! On L3 Switch
show ip route
show interfaces vlan 10
show ip interface brief | include Vlan

! Connectivity test
ping 192.168.30.10 source 192.168.20.10
traceroute 192.168.40.10 source 192.168.10.1
```

### STP

```
show spanning-tree
show spanning-tree vlan 10
show spanning-tree vlan 10 detail
show spanning-tree summary
show spanning-tree interface FastEthernet0/1 detail
```

### Port Security

```
show port-security
show port-security interface FastEthernet0/1
show port-security address
show interfaces FastEthernet0/1 | include err-disabled
```

---

## Troubleshooting Notes

### Devices in same VLAN cannot ping each other

```
SW-ACC1# show vlan brief
```

Verify both ports are in the same VLAN. A port not listed under a VLAN is either in VLAN 1 (default) or misconfigured.

Check port mode:
```
show interfaces FastEthernet0/1 switchport
! Administrative Mode: static access
! Access Mode VLAN: 20  ← must match both devices
```

---

### Cross-VLAN ping failing (inter-VLAN routing not working)

**Check 1:** Gateway configured on PC (must point to SVI or subinterface IP)

**Check 2:** SVI is up
```
SW-DIST# show interfaces vlan 20
! Vlan20 is up, line protocol is up
! If "down/down" — no active ports in VLAN 20 on this switch
```

**Check 3:** IP routing enabled (L3 switch only)
```
SW-DIST# show ip routing
! IP routing: enabled
```

**Check 4:** Trunk carrying the VLAN
```
show interfaces GigabitEthernet0/1 trunk
! Verify VLAN appears in "VLANs in spanning tree forwarding state"
```

---

### Trunk not forming

Check both sides are set to trunk mode and same native VLAN:

```
show interfaces GigabitEthernet0/1 switchport
! Administrative Mode: trunk
! Operational Mode: trunk
! Native VLAN: 99  ← must match on both ends
```

Native VLAN mismatch causes CDP warnings and potential traffic issues:
```
SW-ACC1# show interfaces GigabitEthernet0/1 trunk
! Native VLAN discrepancy warning appears here
```

Fix: Set native VLAN to 99 on both sides.

---

### Port in err-disable state

```
show interfaces FastEthernet0/1 status
! err-disabled

show log | include FastEthernet0/1
! Shows reason: psecure-violation, bpduguard, etc.
```

Recovery:
```
interface FastEthernet0/1
 shutdown
 no shutdown
```

Or set auto-recovery:
```
errdisable recovery cause psecure-violation
errdisable recovery interval 60
```

---

### VLAN not in trunk allowed list

```
show interfaces GigabitEthernet0/1 trunk
! "VLANs allowed on trunk: 1-4094"  ← check this line
```

If VLAN 30 is missing:
```
interface GigabitEthernet0/1
 switchport trunk allowed vlan add 30
```

---

### STP topology causing high convergence time

Enable RSTP (Rapid PVST+) on all switches — reduces convergence from 30–50s to under 1s:

```
spanning-tree mode rapid-pvst
```

Ensure PortFast only on access ports — never on trunk/uplink ports.

---

## Screenshots

> Add your own screenshots under `screenshots/` after lab completion.

| Screenshot | Description |
|---|---|
| `screenshots/01-vlan-brief.png` | `show vlan brief` — all 4 VLANs active |
| `screenshots/02-trunk-status.png` | `show interfaces trunk` — VLANs allowed and active |
| `screenshots/03-roas-subifs.png` | Router subinterfaces for all VLANs |
| `screenshots/04-svi-routing.png` | L3 switch routing table with VLAN subnets |
| `screenshots/05-stp-root.png` | STP showing SW-DIST as Root Bridge |
| `screenshots/06-portfast-bpduguard.png` | Access port with PortFast and BPDU Guard |
| `screenshots/07-port-security.png` | Port security sticky MAC table |
| `screenshots/08-cross-vlan-ping.png` | Successful ping from VLAN 20 to VLAN 30 |

---

## Future Improvements

- [ ] Add DHCP server per VLAN (on L3 switch or dedicated server)
- [ ] Implement VLAN Access Control Lists (VACLs) to block Guest → Servers traffic
- [ ] Configure VTP (VLAN Trunking Protocol) for centralized VLAN management
- [ ] Add EtherChannel (LACP) between distribution and access switches for redundancy
- [ ] Simulate a rogue switch connection and observe BPDU Guard response
- [ ] Integrate VLAN topology with OSPF lab (Router connected to L3 switch)
- [ ] Add wireless AP simulation with separate Management and Guest SSIDs
- [ ] Monitor VLAN traffic using Zabbix SNMP (connect to Zabbix monitoring lab)

---

## Author

**Yoga Prasetya**  
Infrastructure & Network Engineering Enthusiast  
[GitHub](https://github.com/setya7togk) · [LinkedIn](https://www.linkedin.com/in/yoga-prasetya7731/) · [tkjlab.com](https://tkjlab.com)

---

> Lab topology reflects a controlled simulation environment using PNETLab and Cisco Packet Tracer.  
> Switch/router images must be sourced independently — not included in this repository.
