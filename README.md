# ai-dev-proxy-toolkit

Practical, lightweight scripts and routing rulesets for developers working with **AI coding tools (ChatGPT / Claude / Cursor / Gemini)**, **Windows corporate LAN / RDP (3389) split-tunneling**, and **Linux / NAS CLI & Docker proxy workflows** without breaking SSH or internal networks.

## Repository Structure

```text
ai-dev-proxy-toolkit/
├── linux/
│   └── proxy-toggle.sh           # Toggle terminal/Git proxy, measure TTFB, generate dockerd drop-in
├── rules/
│   ├── mihomo-ai-and-rdp.yaml    # Mihomo / Clash Verge / FlClash override (AI non-HK + LAN/RDP direct)
│   └── singbox-dev-ruleset.json  # sing-box / v2rayN route rules snippet for dev & RDP isolation
├── windows/
│   └── check-tun-rdp.ps1         # Read-only Windows 10/11 TUN, route, proxy & RDP conflict checker
├── docs/
│   └── index.html                # Static documentation site for GitHub Pages
└── LICENSE                       # MIT
```

## 1. Linux / Ubuntu / Debian / NAS Terminal & Docker Proxy

Avoid enabling full-device TUN routing on remote Linux servers (which often cuts off active SSH sessions). Instead, bind a local loopback proxy and toggle environment variables cleanly:

```bash
# Enable proxy for current shell & Git
source ./linux/proxy-toggle.sh on http://127.0.0.1:7890

# Verify GitHub / Docker Hub / Google connectivity and TTFB
./linux/proxy-toggle.sh status

# Generate systemd drop-in snippet for dockerd (docker pull acceleration)
./linux/proxy-toggle.sh docker-snippet http://127.0.0.1:7890

# Disable proxy cleanly
source ./linux/proxy-toggle.sh off
```

## 2. Mihomo (Clash Verge Rev / FlClash) & sing-box Rulesets

- **`rules/mihomo-ai-and-rdp.yaml`**: Excludes RFC 1918 private subnets (`10/8`, `172.16/12`, `192.168/16`), CGNAT (`100.64/10`), Windows `mstsc.exe` (TCP/UDP 3389), and domestic developer mirrors (`npmmirror`, `tsinghua`, `aliyun`) from the tunnel, while pinning OpenAI, Anthropic, Cursor, and Gemini domains to a dedicated non-HK policy group (`AI-Clean`).
- **`rules/singbox-dev-ruleset.json`**: Equivalent route rule snippet for sing-box / v2rayN v6.40+.

## 3. Windows 10/11 TUN & RDP Conflict Diagnostics

Run the read-only PowerShell diagnostic script whenever enabling TUN mode causes corporate OA, NAS shares, or Remote Desktop (`mstsc`) to drop:

```powershell
powershell -ExecutionPolicy Bypass -File .\windows\check-tun-rdp.ps1
```

It inspects active Wintun/TAP/VPN adapters, `0.0.0.0/0` default route metrics, private subnet routes, residual WinINET system proxy keys, and conflicting enterprise VPN processes (`EasyConnect`, `AnyConnect`, `GlobalProtect`, etc.).

## Troubleshooting References

For more detailed step-by-step troubleshooting guides on specific environments:

- [AI Tools Network & Region Troubleshooting Guide (ChatGPT / Claude / Cursor / Gemini)](https://www.gsldvpn.com/guides/ai-tools-network.html) — diagnosing unsupported-region errors, IDE HTTP/2 stream timeouts, and session stability.
- [Windows 10/11 TUN Mode & Corporate LAN / RDP Split-Tunneling Guide](https://www.gsldvpn.com/guides/windows-remote-work.html) — preventing conflicts between TUN adapters, enterprise SSL VPNs, and port 3389 RDP.
- [Ubuntu / Debian / NAS CLI & Docker Proxy Configuration Guide](https://www.gsldvpn.com/guides/linux-cli-proxy.html) — safe loopback proxy setup that keeps SSH intact.
- [Out-of-the-Box Multi-Platform Client Reference](https://www.gsldvpn.com/) — if you prefer a pre-configured client without maintaining custom Mihomo or sing-box rules manually.

## License

MIT License. See [LICENSE](LICENSE).
