#!/bin/bash
# verify-vlans.sh — Run verification commands for each VLAN lab module
# Usage: ./verify-vlans.sh [module]
# Modules: vlan, trunk, roas, l3switch, stp, portsec, all

MODULE=${1:-all}

echo "============================================================"
echo " VLAN Segmentation Lab — Verification Script"
echo "============================================================"
echo ""

run_vlan_checks() {
    echo "── Module 1: VLAN Creation ──────────────────────────────"
    cat <<'EOF'
Commands to run on SW-ACC1, SW-ACC2, SW-DIST:

  show vlan brief
  show vlan id 10
  show vlan id 20
  show vlan id 30
  show vlan id 40
  show vlan id 99

Expected output:
  VLAN  Name       Status    Ports
  10    Management active    Fa0/1
  20    Staff      active    Fa0/2
  30    Servers    active    Fa0/3
  40    Guest      active    Fa0/4
  99    Native     active    Fa0/5-24 (unused/shutdown)

EOF
}

run_trunk_checks() {
    echo "── Module 2: Trunk Configuration ───────────────────────"
    cat <<'EOF'
Commands to run on SW-DIST, SW-ACC1, SW-ACC2:

  show interfaces trunk
  show interfaces GigabitEthernet0/1 trunk
  show interfaces GigabitEthernet0/2 trunk

Expected output (SW-DIST Gi0/1):
  Port      Mode   Encap   Status   Native VLAN
  Gi0/1     on     802.1q  trunking 99

  VLANs allowed and active: 10,20,30,40,99

Verify native VLAN matches on both ends:
  show cdp neighbors detail | include Native
  (No CDP native VLAN mismatch warnings should appear)

EOF
}

run_roas_checks() {
    echo "── Module 3: Router-on-a-Stick ──────────────────────────"
    cat <<'EOF'
Commands to run on R1:

  show ip interface brief
  show interfaces GigabitEthernet0/0.10
  show ip route connected

Expected subinterface state:
  Gi0/0.10   192.168.10.1   YES manual  up  up
  Gi0/0.20   192.168.20.1   YES manual  up  up
  Gi0/0.30   192.168.30.1   YES manual  up  up
  Gi0/0.40   192.168.40.1   YES manual  up  up

Connectivity test (from R1):
  ping 192.168.10.10 source GigabitEthernet0/0.10
  ping 192.168.20.10 source GigabitEthernet0/0.10
  ping 192.168.30.10 source GigabitEthernet0/0.10
  ping 192.168.40.10 source GigabitEthernet0/0.10

Cross-VLAN test:
  ping 192.168.30.10 source GigabitEthernet0/0.20

EOF
}

run_l3switch_checks() {
    echo "── Module 4: L3 Switch (SVIs) ───────────────────────────"
    cat <<'EOF'
Commands to run on SW-DIST:

  show ip route
  show interfaces vlan 10
  show interfaces vlan 20
  show interfaces vlan 30
  show interfaces vlan 40
  show ip dhcp binding
  show ip dhcp pool

Expected routing table entries:
  C  192.168.10.0/24 is directly connected, Vlan10
  C  192.168.20.0/24 is directly connected, Vlan20
  C  192.168.30.0/24 is directly connected, Vlan30
  C  192.168.40.0/24 is directly connected, Vlan40
  S* 0.0.0.0/0 [1/0] via 10.0.0.1

Cross-VLAN ping from SW-DIST:
  ping 192.168.20.10 source Vlan10
  ping 192.168.30.10 source Vlan20
  ping 192.168.40.10 source Vlan30

EOF
}

run_stp_checks() {
    echo "── Module 5: STP / RSTP ─────────────────────────────────"
    cat <<'EOF'
Commands to run on all switches:

  show spanning-tree vlan 10
  show spanning-tree vlan 20
  show spanning-tree vlan 30
  show spanning-tree vlan 40
  show spanning-tree summary

On SW-DIST (root bridge verification):
  show spanning-tree vlan 10 | include Root

Expected: SW-DIST should show "This bridge is the root"
Priority: 4096 for all VLANs

On SW-ACC1 / SW-ACC2 (secondary root):
  Root Port should point toward SW-DIST
  Priority: should show 28xxx (secondary root)

Verify PortFast on access ports:
  show spanning-tree interface FastEthernet0/1 detail | include PortFast

EOF
}

run_portsec_checks() {
    echo "── Module 6: Port Security ──────────────────────────────"
    cat <<'EOF'
Commands to run on SW-ACC1, SW-ACC2:

  show port-security
  show port-security interface FastEthernet0/1
  show port-security address
  show mac address-table

Expected port-security output (per port):
  Port Security              : Enabled
  Port Status                : Secure-up
  Violation Mode             : Restrict
  Maximum MAC Addresses      : 1
  Sticky MAC Addresses       : 1 (after first host connects)
  Security Violation Count   : 0

Test violation (connect a second device):
  Security Violation Count should increment
  Port should NOT go err-disabled (restrict mode = log-only)

BPDU Guard check:
  show spanning-tree interface FastEthernet0/1 detail | include BPDU

EOF
}

case "$MODULE" in
    vlan)
        run_vlan_checks
        ;;
    trunk)
        run_trunk_checks
        ;;
    roas)
        run_roas_checks
        ;;
    l3switch)
        run_l3switch_checks
        ;;
    stp)
        run_stp_checks
        ;;
    portsec)
        run_portsec_checks
        ;;
    all)
        run_vlan_checks
        run_trunk_checks
        run_roas_checks
        run_l3switch_checks
        run_stp_checks
        run_portsec_checks
        echo "── End-to-End Connectivity Summary ──────────────────────"
        cat <<'EOF'
Full lab verification matrix:

From PC1 (VLAN10, 192.168.10.10):
  ping 192.168.10.11  → PC2 same VLAN  (should work — no routing needed)
  ping 192.168.20.10  → PC5 VLAN20     (should work — inter-VLAN routing)
  ping 192.168.30.10  → PC7 VLAN30     (should work — inter-VLAN routing)
  ping 192.168.40.10  → PC8 VLAN40     (should work — inter-VLAN routing)

Check routing:
  traceroute 192.168.30.10 source 192.168.10.10

Hop 1 should be the gateway (192.168.10.1 or SW-DIST SVI/R1 subif)
Hop 2 should be the destination

EOF
        ;;
    *)
        echo "Usage: $0 [vlan|trunk|roas|l3switch|stp|portsec|all]"
        echo "Default: all"
        exit 1
        ;;
esac

echo "============================================================"
echo " Verification complete. Review output above."
echo "============================================================"
