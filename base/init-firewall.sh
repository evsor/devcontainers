#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

# === STAGE 1: IMMEDIATE LOCKDOWN ===
# Set DROP policies before anything else so there is no open window
# during hostname resolution. Loopback and DNS are the only exceptions
# needed at this stage.
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT DROP
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A INPUT  -p udp --sport 53 -j ACCEPT

# Block all IPv6 — no IPv6 allowlist exists, drop everything except loopback
ip6tables -P INPUT DROP
ip6tables -P FORWARD DROP
ip6tables -P OUTPUT DROP
ip6tables -A INPUT  -i lo -j ACCEPT
ip6tables -A OUTPUT -o lo -j ACCEPT
echo "IPv6 blocked"

# Save Docker's internal DNS nat rules before any flushing
DOCKER_DNS_RULES=$(iptables-save -t nat | grep "127\.0\.0\.11" || true)

# Build the ipset while the DROP+DNS rules are active (no open window)
ipset destroy allowed-domains 2>/dev/null || true
ipset create allowed-domains hash:net

add_to_ipset() {
    local file="$1"
    local label="$2"
    if [ ! -f "$file" ]; then
        echo "ERROR: $label file not found at $file"
        exit 1
    fi
    echo "Loading $label..."
    while IFS= read -r entry || [ -n "$entry" ]; do
        [[ -z "$entry" || "$entry" == \#* ]] && continue
        if [[ "$entry" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}/[0-9]{1,2}$ ]]; then
            echo "Adding CIDR $entry"
            ipset add allowed-domains "$entry"
        else
            echo "Resolving $entry..."
            ips=$(dig @1.1.1.1 +noall +answer A "$entry" | awk '$4 == "A" {print $5}')
            if [ -z "$ips" ]; then
                echo "ERROR: Failed to resolve $entry"
                exit 1
            fi
            while read -r ip; do
                if [[ ! "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
                    echo "ERROR: Invalid IP from DNS for $entry: $ip"
                    exit 1
                fi
                echo "Adding $ip for $entry"
                ipset add --exist allowed-domains "$ip"
            done < <(echo "$ips")
        fi
    done < "$file"
}

add_to_ipset "$(dirname "$0")/allowed-github-ips" "GitHub IP ranges"
add_to_ipset "$(dirname "$0")/allowed-hosts" "allowed hosts"

# Detect host IP before flushing the routing table rules
HOST_IP=$(ip route | grep default | cut -d" " -f3)
if [ -z "$HOST_IP" ]; then
    echo "ERROR: Failed to detect host IP"
    exit 1
fi
echo "Host IP detected as: $HOST_IP"

# === STAGE 2: REBUILD FULL RULESET ===
# DROP policies are already in place so the brief window while rules are
# being re-added is closed (traffic is dropped, not allowed).
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X
iptables -t mangle -F
iptables -t mangle -X

if [ -n "$DOCKER_DNS_RULES" ]; then
    echo "Restoring Docker DNS rules..."
    iptables -t nat -N DOCKER_OUTPUT 2>/dev/null || true
    iptables -t nat -N DOCKER_POSTROUTING 2>/dev/null || true
    echo "$DOCKER_DNS_RULES" | xargs -L 1 iptables -t nat
else
    echo "No Docker DNS rules to restore"
fi

# Allow outbound DNS
iptables -A OUTPUT -p udp --dport 53 -j ACCEPT
iptables -A INPUT  -p udp --sport 53 -j ACCEPT

# Allow loopback
iptables -A INPUT  -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# Allow inbound from Docker host (VS Code server startup handshake)
iptables -A INPUT -s "$HOST_IP" -j ACCEPT

# Allow established/related first so responses to approved outbound are accepted
iptables -A INPUT  -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow outbound HTTPS only to allowlisted IPs (port 22 removed — HTTPS-only git)
iptables -A OUTPUT -p tcp --dport 443 -m set --match-set allowed-domains dst -j ACCEPT

# Explicitly REJECT everything else for immediate feedback
iptables -A OUTPUT -j REJECT --reject-with icmp-admin-prohibited

echo "Firewall configuration complete"
echo "Verifying firewall rules..."

if curl --connect-timeout 5 https://example.com >/dev/null 2>&1; then
    echo "ERROR: Firewall verification failed - was able to reach https://example.com"
    exit 1
else
    echo "Firewall verification passed - unable to reach https://example.com as expected"
fi

if ! curl --connect-timeout 5 https://api.github.com/zen >/dev/null 2>&1; then
    echo "ERROR: Firewall verification failed - unable to reach https://api.github.com"
    exit 1
else
    echo "Firewall verification passed - able to reach https://api.github.com as expected"
fi
