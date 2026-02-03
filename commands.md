# Quick Reference Commands

Target iOS Device:
- IPv4: `10.0.0.205`
- IPv6: `2601:47:5585:28b0::822f`
- Link-local: `fe80::14e6:7488:cb12:14de`
- MAC: `82:bf:82:29:9f:1a`
- Interface: `en0`

## Raw tcpdump Commands

### All Traffic
```bash
sudo tcpdump -i en0 -nn -vvv host 10.0.0.205
```

### DNS (port 53) - queries, CNAMEs, responses
```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205 and port 53'
```

### TCP Only
```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205 and tcp'
```

### UDP Only
```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205 and udp'
```

### HTTP/HTTP2/HTTPS (ports 80, 443)
```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205 and (port 80 or port 443)'
```

### iMessage / APNs / Chat Traffic
iMessage uses Apple Push Notification service (APNs):
- Port 5223 (APNs persistent connection)
- Port 443 (HTTPS fallback)
- Ports 3478-3497 (STUN/TURN for FaceTime/calls)

```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205 and (port 5223 or port 443 or portrange 3478-3497)'
```

### Save to PCAP (for Wireshark analysis)
```bash
sudo tcpdump -i en0 -nn -vvv 'host 10.0.0.205' -w capture.pcap
```

### Filter by MAC Address
```bash
sudo tcpdump -i en0 -nn -vvv 'ether host 82:bf:82:29:9f:1a'
```

### IPv6 Specific
```bash
sudo tcpdump -i en0 -nn -vvv 'host 2601:47:5585:28b0::822f'
```

## Wireshark Filters (for .pcap files)

```
# All device traffic
ip.addr == 10.0.0.205

# DNS with CNAMEs
ip.addr == 10.0.0.205 && dns

# HTTP/2
ip.addr == 10.0.0.205 && http2

# TLS handshakes (see SNI hostnames)
ip.addr == 10.0.0.205 && tls.handshake.type == 1

# APNs/iMessage
ip.addr == 10.0.0.205 && (tcp.port == 5223 || tcp.port == 443)
```

## Notes

- iMessage is encrypted end-to-end; you'll see connection metadata only
- Use `-X` flag to see packet hex/ASCII dump
- Use `-A` flag for ASCII-only output
- Add `-c 100` to capture only 100 packets
