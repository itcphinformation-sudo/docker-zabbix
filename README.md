# Zabbix Server (Docker) — UI at localhost:3070

Zabbix Server 7.0 + PostgreSQL + Web UI + Agent download portal

- UI: `http://localhost:3070`
- Agent portal: `http://localhost:3071`
- GitHub: [`itcphinformation-sudo/docker-zabbix`](https://github.com/itcphinformation-sudo/docker-zabbix)
- Docker Hub portal image: [`informationcph/zabbix-agent-portal`](https://hub.docker.com/r/informationcph/zabbix-agent-portal)

## Quick start

```powershell
copy .env.example .env
docker compose up -d --build
```

| รายการ | ค่าเริ่มต้น |
|--------|-------------|
| Username | `Admin` |
| Password | `zabbix` |

## Ports

| Port | ใช้ทำอะไร |
|------|-----------|
| `3070` | Web UI |
| `3071` | หน้าโหลด Agent Installer |
| `10051` | Zabbix Server (ให้ Agent เชื่อมต่อ) |

## Docker Hub

Build & push agent portal:

```powershell
docker login
$env:DOCKERHUB_USER="informationcph"
.\scripts\push-dockerhub.ps1
```

Pull only the portal image:

```powershell
docker pull informationcph/zabbix-agent-portal:latest
```

## ติดตั้ง Agent บนเครื่องลูก

เปิด `http://<IP-เครื่อง>:3071` แล้วโหลด `.bat` (Windows) หรือ `.sh` (Linux)

```powershell
.\clients\install-agent-windows.bat 192.168.5.253
```

```bash
sudo bash clients/install-agent-linux.sh 192.168.5.253
```

## Useful commands

```powershell
docker compose ps
docker compose logs -f
docker compose down
docker compose down -v   # ลบข้อมูล DB ด้วย
```
