#!/bin/bash
# ============================================================
#  VidalCompany - Universal VPN Fix Script
#  Supports:
#   - OpenVPN
#   - NPV Tunnel / SSH Tunnel
#   - Cisco AnyConnect
#   - Netman
#   - Shahan Panel
#
#  Author: VidalCompany
#  Signature: VidalCompany Secure Network Division
# ============================================================

set -e

echo "[+] VidalCompany VPN Fix Script started..."

### 1. Enable IP Forwarding
echo "[+] Enabling IP Forwarding..."
sysctl -w net.ipv4.ip_forward=1 >/dev/null
sed -i 's/^#\?net.ipv4.ip_forward=.*/net.ipv4.ip_forward=1/' /etc/sysctl.conf

### 2. Flush existing iptables rules
echo "[+] Flushing existing iptables rules..."
iptables -F
iptables -t nat -F
iptables -X

### 3. Set default policies (Shahan-safe)
echo "[+] Setting default iptables policies..."
iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
iptables -P FORWARD ACCEPT

### 4. Universal NAT for all VPN / Tunnel services
echo "[+] Applying universal NAT (MASQUERADE)..."
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

### 5. Forward rules for tunnels and accounting
echo "[+] Applying FORWARD rules..."
iptables -A FORWARD -i tun+ -o eth0 -j ACCEPT
iptables -A FORWARD -i vetoon -o eth0 -j ACCEPT
iptables -A FORWARD -i eth0 -o tun+ -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i eth0 -o vetoon -m state --state RELATED,ESTABLISHED -j ACCEPT

### 6. MTU hardening (DPI-safe)
echo "[+] Applying MTU hardening..."
ip link show tun0 &>/dev/null && ip link set tun0 mtu 1300 || true
ip link show vetoon &>/dev/null && ip link set vetoon mtu 1300 || true

### 7. Disable ICMP redirects (stability)
echo "[+] Disabling ICMP redirects..."
sysctl -w net.ipv4.conf.all.accept_redirects=0 >/dev/null
sysctl -w net.ipv4.conf.default.accept_redirects=0 >/dev/null

### 8. Show final routing table
echo "[+] Final routing table:"
ip route

echo "------------------------------------------------------------"
echo "[✓] VidalCompany VPN Fix Script applied successfully"
echo "[✓] All tunnels should now pass traffic correctly"
echo "------------------------------------------------------------"
