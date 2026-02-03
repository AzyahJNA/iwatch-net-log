#!/bin/bash
# iWatch Net Log - Network Monitor for iOS Device
# Target: 10.0.0.205 / 2601:47:5585:28b0::822f / fe80::14e6:7488:cb12:14de
# MAC: 82.bf.82.29.9f.1a
# Interface: en0

IFACE="en0"
IPV4="10.0.0.205"
IPV6="2601:47:5585:28b0::822f"
IPV6_LL="fe80::14e6:7488:cb12:14de"
MAC="82:bf:82:29:9f:1a"
LOG_DIR="./logs"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

mkdir -p "$LOG_DIR"

HOST_FILTER="host $IPV4 or host $IPV6 or host $IPV6_LL"

usage() {
    echo "Usage: sudo $0 <command>"
    echo ""
    echo "Commands:"
    echo "  all        - Capture all traffic from device"
    echo "  dns        - DNS queries and responses (port 53)"
    echo "  tcp        - TCP traffic only"
    echo "  udp        - UDP traffic only"
    echo "  http       - HTTP/HTTPS traffic (ports 80, 443)"
    echo "  imessage   - iMessage/APNs traffic (ports 5223, 443)"
    echo "  live       - Live verbose output (no file)"
    echo ""
    exit 1
}

case "$1" in
    all)
        echo "[*] Capturing ALL traffic from $IPV4..."
        sudo tcpdump -i "$IFACE" -nn -vvv -X \
            "($HOST_FILTER)" \
            -w "$LOG_DIR/all_$TIMESTAMP.pcap"
        ;;
    dns)
        echo "[*] Capturing DNS traffic (queries, CNAMEs, responses)..."
        sudo tcpdump -i "$IFACE" -nn -vvv \
            "($HOST_FILTER) and port 53" \
            -w "$LOG_DIR/dns_$TIMESTAMP.pcap"
        ;;
    tcp)
        echo "[*] Capturing TCP traffic..."
        sudo tcpdump -i "$IFACE" -nn -vvv \
            "($HOST_FILTER) and tcp" \
            -w "$LOG_DIR/tcp_$TIMESTAMP.pcap"
        ;;
    udp)
        echo "[*] Capturing UDP traffic..."
        sudo tcpdump -i "$IFACE" -nn -vvv \
            "($HOST_FILTER) and udp" \
            -w "$LOG_DIR/udp_$TIMESTAMP.pcap"
        ;;
    http)
        echo "[*] Capturing HTTP/HTTP2/HTTPS traffic (80, 443, 8080)..."
        sudo tcpdump -i "$IFACE" -nn -vvv \
            "($HOST_FILTER) and (port 80 or port 443 or port 8080)" \
            -w "$LOG_DIR/http_$TIMESTAMP.pcap"
        ;;
    imessage)
        echo "[*] Capturing iMessage/APNs/Chat traffic..."
        echo "    APNs: 5223, 443 | FaceTime: 3478-3497"
        sudo tcpdump -i "$IFACE" -nn -vvv \
            "($HOST_FILTER) and (port 5223 or port 443 or portrange 3478-3497)" \
            -w "$LOG_DIR/imessage_$TIMESTAMP.pcap"
        ;;
    live)
        echo "[*] Live monitoring (Ctrl+C to stop)..."
        sudo tcpdump -i "$IFACE" -nn -vvv -l \
            "($HOST_FILTER)"
        ;;
    *)
        usage
        ;;
esac
