# VLAN Concepts Reference

Quick reference for concepts used across all lab modules.

## What is a VLAN?

A VLAN (Virtual LAN) logically segments a physical switch into multiple isolated broadcast domains. Devices in different VLANs cannot communicate at Layer 2 — they need a Layer 3 device (router or L3 switch) to route between them.

```
Without VLANs:                     With VLANs:
┌─────────────────────┐            ┌─────────────────────┐
│       Switch        │            │       Switch        │
│  [All devices in    │            │  [VLAN10][VLAN20]   │
│   one broadcast     │            │  [VLAN30][VLAN40]   │
│   domain]           │            │  [Isolated domains] │
└─────────────────────┘            └─────────────────────┘
```

## Port Types

| Port Type | Description | Tagged? | Use Case |
|---|---|---|---|
| Access | Belongs to one VLAN | No (untagged) | End devices (PC, printer, IP phone) |
| Trunk | Carries multiple VLANs | Yes (802.1Q) | Switch-to-switch, switch-to-router |
| Routed | Layer 3 port — no VLAN | N/A | L3 switch uplink to router |
| SVI | Logical interface for a VLAN | N/A | L3 routing gateway per VLAN |

## 802.1Q VLAN Tagging

Trunk links use 802.1Q to tag frames with a VLAN ID (12-bit field = VLANs 1–4094):

```
Original Frame:
┌──────┬──────┬─────────┬──────┐
│ DST  │ SRC  │  Type   │ Data │
└──────┴──────┴─────────┴──────┘

Tagged Frame (802.1Q):
┌──────┬──────┬──────────────┬─────────┬──────┐
│ DST  │ SRC  │ 802.1Q Tag   │  Type   │ Data │
│      │      │ TPID + TCI   │         │      │
│      │      │ (4 bytes)    │         │      │
└──────┴──────┴──────────────┴─────────┴──────┘
               │
               ├── TPID: 0x8100 (identifies 802.1Q)
               └── TCI:  PCP (3 bits) + DEI (1 bit) + VLAN ID (12 bits)
```

## Native VLAN

The native VLAN carries **untagged** traffic on a trunk link. Both ends of a trunk must agree on the native VLAN (default is VLAN 1 — change to an unused VLAN for security).

```
! Mismatch causes CDP warning:
%CDP-4-NATIVE_VLAN_MISMATCH: Native VLAN mismatch discovered on GigabitEthernet0/1
```

## Inter-VLAN Routing Methods

### Method 1 — Router-on-a-Stick (RoaS)

```
Router
  Gi0/0 ──────────── SW trunk
  Gi0/0.10 → VLAN 10 gateway
  Gi0/0.20 → VLAN 20 gateway
```

- ✅ Works with any router
- ✅ Simple to configure
- ❌ Single physical link = bandwidth bottleneck
- ❌ Router CPU processes all inter-VLAN traffic

### Method 2 — Layer 3 Switch (SVIs)

```
SW-DIST
  interface Vlan10 → 192.168.10.1
  interface Vlan20 → 192.168.20.1
  ip routing enabled
```

- ✅ Hardware-based routing — wire-speed performance
- ✅ No external router needed
- ✅ Enterprise standard
- ❌ Requires L3-capable switch

## STP Port Roles and States

### Port Roles

| Role | Description |
|---|---|
| Root Port | Best path toward root bridge — one per non-root switch |
| Designated Port | Forwards traffic on a segment — one per link |
| Blocked / Alternate | Backup path — does not forward (loop prevention) |

### Port States (STP)

```
Blocking → Listening → Learning → Forwarding
  (15s)       (15s)      (30s total before forwarding)
```

### Port States (RSTP — much faster)

```
Discarding → Learning → Forwarding
  (near-instant for edge ports with PortFast)
```

### Root Bridge Election

The switch with the lowest **Bridge ID** wins:
- Bridge ID = Priority (16-bit) + MAC address
- Default priority: 32768
- Set lower priority to force root: `spanning-tree vlan X priority 4096`

## VLAN Security Best Practices

| Practice | Why |
|---|---|
| Change native VLAN from VLAN 1 | VLAN 1 is default — targeted in attacks |
| Shutdown unused ports | Prevents unauthorized device connections |
| Assign unused ports to a dead VLAN | Defense in depth |
| Enable BPDU Guard on access ports | Prevents rogue switch STP manipulation |
| Enable Port Security | Restricts MAC addresses per port |
| Restrict trunk allowed VLANs | Only permit VLANs that need to traverse the trunk |

## IP Address Plan (This Lab)

| VLAN | Subnet | Gateway | Range | Broadcast |
|---|---|---|---|---|
| 10 | 192.168.10.0/24 | 192.168.10.1 | .2–.254 | .255 |
| 20 | 192.168.20.0/24 | 192.168.20.1 | .2–.254 | .255 |
| 30 | 192.168.30.0/24 | 192.168.30.1 | .2–.254 | .255 |
| 40 | 192.168.40.0/24 | 192.168.40.1 | .2–.254 | .255 |

## End Device Configuration

Each PC must be configured with:
- IP address in its VLAN subnet
- Subnet mask: 255.255.255.0
- Default gateway: VLAN gateway IP (192.168.X.1)

```
! Example: PC in VLAN 20
IP:      192.168.20.10
Mask:    255.255.255.0
Gateway: 192.168.20.1
```
