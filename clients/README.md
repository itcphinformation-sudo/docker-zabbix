# Client Agent installers

สคริปต์ติดตั้ง Zabbix Agent 7.0 ชี้ไปที่ Server อัตโนมัติ

ค่าเริ่มต้น Server: `192.168.5.253`

## Windows — แนะนำ `.bat` (ดับเบิลคลิก)

1. ดาวน์โหลดจาก `http://192.168.5.253:3071`
2. ดับเบิลคลิก `install-agent-windows.bat`
3. กด Yes เมื่อขึ้น UAC (ขอสิทธิ์ Admin)

หรือรันจากโฟลเดอร์นี้:

```bat
install-agent-windows.bat
install-agent-windows.bat 192.168.5.253 PC-ACCOUNTING
```

มี `.ps1` สำรองด้วย:

```powershell
.\install-agent-windows.ps1 -Server 192.168.5.253 -Hostname PC-ACCOUNTING
```

## Linux (รันด้วย sudo)

```bash
sudo bash install-agent-linux.sh
sudo bash install-agent-linux.sh 192.168.5.253 web-01
```

## หลังติดตั้ง — สร้าง Host ใน UI

1. เปิด `http://192.168.5.253:3070`
2. **Data collection → Hosts → Create host**
3. Host name = ค่า Hostname ที่ใช้ตอนติดตั้ง
4. Agent interface = IP เครื่องลูก / Port `10050`
5. Template = `Windows by Zabbix agent` หรือ `Linux by Zabbix agent`
