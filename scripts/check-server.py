"""Checks the HomeDesk server from outside: open and closed ports, UDP reply, key enforcement.

Usage: python scripts/check-server.py <host> [device-id]
Sends only small protocol probes; registers nothing. With a device ID it also asks the
server whether that device is online.
"""
import socket
import sys

host = sys.argv[1]
ok = True


def report(name, passed, detail=""):
    global ok
    ok = ok and passed
    print(f"{'OK  ' if passed else 'FAIL'} {name} {detail}")


def tcp_open(port):
    try:
        with socket.create_connection((host, port), timeout=8):
            return True
    except OSError:
        return False


def field(number, wire, payload):
    return bytes([number << 3 | wire]) + payload


def blob(number, data):  # length-delimited field, short payloads only
    assert len(data) < 128
    return field(number, 2, bytes([len(data)]) + data)


for port in (21115, 21116, 21117):
    report(f"tcp {port} open", tcp_open(port))
# Some VPN/proxy tunnels accept every TCP connection locally. Then "open" and "closed" cannot be
# told apart from here: a port nobody listens on shows it.
if tcp_open(21999):
    print("SKIP closed-port checks: this network path accepts any TCP connection (VPN/proxy).")
    print("     Turn the VPN off, or check 'ufw status' and /var/log/ufw.log on the server.")
else:
    for port in (21114, 21118, 21119):
        report(f"tcp {port} closed", not tcp_open(port))

# RendezvousMessage.register_peer (6) -> register_peer_response (7)
with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as udp:
    udp.settimeout(8)
    try:
        udp.sendto(blob(6, blob(1, b"homedesk-probe")), (host, 21116))
        reply = udp.recv(2048)
        report("udp 21116 answers", reply[:1] == bytes([7 << 3 | 2]), reply.hex())
    except OSError as e:
        report("udp 21116 answers", False, str(e))

# RendezvousMessage.punch_hole_request (8) with a wrong key -> failure = LICENSE_MISMATCH (3)
message = blob(8, blob(1, b"123456789") + blob(3, b"wrong-key"))
with socket.create_connection((host, 21116), timeout=8) as tcp:
    tcp.sendall(bytes([len(message) << 2]) + message)  # hbb_common length prefix
    data = b""
    try:
        while True:
            chunk = tcp.recv(4096)
            if not chunk:
                break
            data += chunk
    except OSError:
        pass
# punch_hole_response (11) containing field 3 (failure) = 3
report("wrong key is rejected", bytes([11 << 3 | 2]) in data and bytes([3 << 3, 3]) in data, data.hex())

# RendezvousMessage.online_request (23) -> online_response (24); first state bit = first peer.
if len(sys.argv) > 2:
    peer = sys.argv[2].encode()
    body = blob(1, b"homedesk-probe") + blob(2, peer)
    request = bytes([0xBA, 0x01, len(body)]) + body  # field 23, length-delimited
    with socket.create_connection((host, 21115), timeout=8) as tcp:
        tcp.sendall(bytes([len(request) << 2]) + request)
        tcp.settimeout(8)
        try:
            reply = tcp.recv(256)
        except OSError:
            reply = b""
    # prefix, tag c2 01 (field 24), length, tag 0a (states), length, bitmap
    online = len(reply) >= 7 and reply[1:3] == bytes([0xC2, 0x01]) and bool(reply[-1] & 0x80)
    report(f"device {sys.argv[2]} is online", online, reply.hex())

sys.exit(0 if ok else 1)
