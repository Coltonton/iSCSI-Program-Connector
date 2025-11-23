# Connect iSCSI & Mount Script for Plex

A simple **bash script** and **systemd service** to automatically:

- Connect to a  iSCSI target at boot  
- Mount the iSCSI volume to a specified directory  
- Start or restart a specified syctem service 
- Log all actions with timestamps  

This is ideal for Ubuntu Server setups with Plex and network storage.

---

## **Features**

- Auto-login to iSCSI targets if not already connected  
- Detects the iSCSI block device dynamically  
- Mounts to a specified location if not already mounted  
- Starts or restarts Plex Media Server depending on status  
- Logs all actions to `/var/log/ConnectISCSID.log`  
- Fully automated with a systemd service at boot  

---

## **Requirements**


Install required packages on Linux:

```bash
sudo apt update
sudo apt install open-iscsi
``````

---

## **Setup Instructions**

### 1. Save the script

Create the script at `/usr/local/bin/connect_iscsi.sh`:

```bash
sudo nano /usr/local/bin/connect_iscsi.sh
``````

Paste your script into the file and save.

Make it executable:


```bash
sudo chmod +x /usr/local/bin/connect_iscsi.sh 
```
---

### 2. Create systemd service

Create a new service file:

```bash
sudo nano /etc/systemd/system/connect_iscsi.service
```

Paste:

```ini
[Unit]
Description=Connect iSCSI Target, Mount Device, Start Service
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/connect_iscsi.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
```

---

### 3. Enable and start the service

```bash
sudo systemctl daemon-reload
sudo systemctl enable connect_iscsi.service
sudo systemctl start connect_iscsi.service
sudo systemctl status connect_iscsi.service
```

---

### 4. Configuration Variables

Edit variables in the script:

```bash
SERVICE="systemctlServiceName"
TARGET_IQN="iqn.YOUR_TARGET"
TARGET_IP="192.168.X.X"
MOUNT_POINT="/mnt/xxx"
MOUNT_FORMAT="exfat"
```

---

### 5. Logging

All script output is logged to `/var/log/ConnectISCSID.log`.



#### Example Log Output
```bash
RunTime - 11-23-2025 11:10:03S - Log file updated
|✓| Target iqn.2025-11.net.poopoo:truenas:iqn.2025-11.net.poopoo:media is already connected!
|✓| Already Mounted at /mnt/Media
|↺| plexmediaserver is running, restarting...
|✓| plexmediaserver restarted!
```



# **License**

MIT License

Copyright (c) 2025 Coltonton - D3ADCRU7R

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

