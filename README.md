# TIG Monitoring Setup (Telegraf – InfluxDB – Grafana)

This document describes how to set up a complete monitoring and alerting stack using **Telegraf**, **InfluxDB**, and **Grafana** across two devices.

---

## 🖥️ Device 1 – InfluxDB & Grafana

### 1. Install InfluxDB

```bash
wget https://dl.influxdata.com/influxdb/releases/influxdb2-2.7.1.x86_64.rpm
sudo yum localinstall influxdb2-2.7.1.x86_64.rpm
sudo systemctl start influxdb
```

---

### 2. Install Grafana

```bash
sudo tee /etc/yum.repos.d/grafana.repo <<EOF
[grafana]
name=Grafana OSS
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
EOF

sudo dnf install grafana -y
sudo systemctl start grafana-server.service
```

---

## 💻 Device 2 – Telegraf

### 3. Install Telegraf

```bash
cat <<EOF | sudo tee /etc/yum.repos.d/influxdata.repo
[influxdata]
name = InfluxData Repository - Stable
baseurl = https://repos.influxdata.com/rhel/\$releasever/\$basearch/stable
enabled = 1
gpgcheck = 1
gpgkey = https://repos.influxdata.com/influxdata-archive.key
EOF

sudo dnf install telegraf -y
sudo systemctl start telegraf
```

---

### 4. Configure Telegraf Output

Edit `/etc/telegraf/telegraf.conf` and add:

```bash
[[outputs.influxdb_v2]]
  urls = ["http://device1:8086"]
  token = "your_token"
  organization = "test"
  bucket = "vm_metrics"
```

Then open the InfluxDB port on **Device 1** to allow data transfer:

```bash
sudo firewall-cmd --add-port=8086/tcp --permanent
sudo firewall-cmd --reload
```

---

### 5. Add Monitoring Scripts

Place your monitoring scripts (e.g. `file_check_monitor.sh` and `service_port_monitor.sh`) in `/usr/local/bin/`, then set permissions:

```bash
sudo chmod +x /usr/local/bin/file_check_monitor.sh
sudo chown root:telegraf /usr/local/bin/file_check_monitor.sh
sudo chown -R telegraf:telegraf /path/to/files
```

#### Run Telegraf via Cron Job (Daily at Midnight)

```bash
sudo crontab -e
```

Add the following line:

```bash
0 0 * * * /usr/bin/telegraf --config /etc/telegraf/telegraf.conf --config-directory /etc/telegraf/telegraf.d --once
```

---

### 6. Add Extra Config Files

Create the following configuration files in `/etc/telegraf/telegraf.d/`:

#### `/etc/telegraf/telegraf.d/file_check_monitor.conf`

```bash
[[inputs.exec]]
  commands = ["/usr/local/bin/file_check_monitor.sh"]
  data_format = "influx"
  interval = "8h"
  timeout = "1h"
```

#### `/etc/telegraf/telegraf.d/service_port_monitor.conf`

```bash
[[inputs.exec]]
  commands = ["/usr/local/bin/service_port_monitor.sh"]
  data_format = "influx"
  interval = "1m"
  timeout = "30s"
```

Restart Telegraf:

```bash
sudo systemctl restart telegraf
```

---

## 📧 Configure Grafana Email Alerts

Edit `/etc/grafana/grafana.ini`:

```bash
[smtp]
enabled = true
host = smtp.gmail.com:587
user = your_email@gmail.com
password = your_app_password
skip_verify = true
from_address = your_email@gmail.com
from_name = Grafana Alerts
```

Then restart Grafana:

```bash
sudo systemctl restart grafana
```

---

## ✅ Verification & Results

### 🔔 All Alerts

![Alerts](images/Alerts.png)

---

### 🖥️ 1. System Health (Uptime)

- **Graph**
  
  ![server health graph](images/server_health.png)

- **Alert Firing**
  
  ![server health alert firing](images/server_firing.png)

- **Email Notification**
  
  ![server health alert mail](images/server_mail.png)

---

### 📂 2. File Existence Check

- **Graph**
  
  ![files graph](images/file_graph.png)

- **Alert Firing**
  
  ![file firing](images/file_firing.png)

- **Email Notification**
  
  ![file email](images/file_email.png)

---

### ⚙️ 3. Service & Port Monitoring

- **Graph**
  
  ![services & ports gragh](images/svc_port_graph.png)

- **Alert Firing**
  
  ![services & ports alert firing](images/svc_port_firing.png)

- **Email Notifications**
  
  ![port mail](images/port_mail.png)
  
  ![service mail](images/svc_mail.png)

---
## send alerts to SNS Server 
  - SNS server alerts 
  ![SNS server alerts ](images/sns_contact.png)
  - SNS alerts firing 
  ![SNS alerts firing](images/sns_firing.png)
  - SNS server result
  ![Server result](images/sns_server.png)

> [!NOTE]
> All alert queries are provided in this file: [Queries](alerts_query.md)
