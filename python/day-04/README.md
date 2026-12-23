# Day 04 - Python for DevOps 🐍

## Project: Linux Service Monitoring

### 🎯 Objective
Monitor Linux services using Python and identify
running, stopped, and inactive services.

### 🛠️ Technologies Used
- Python 3
- Linux
- systemd
- subprocess Module

### 🚀 Features
- Monitor multiple Linux services
- Detect active and inactive services
- Generate service status warnings
- Display service monitoring reports

### 📁 Project Structure
day-04/
├── service_monitor.py
└── README.md

### ▶️ How to Run

```bash
python3 service_monitor.py
```

### 📊 Sample Output

```text
[OK] sshd is running
[WARNING] nginx status: inactive
[OK] docker is running
[WARNING] postgresql status: inactive
```

### 📚 Concepts Learned
- Python subprocess Module
- Linux systemctl Commands
- Lists and For Loops
- Conditional Statements
- Service Status Monitoring

### 💼 Real-World DevOps Use
This script helps DevOps engineers monitor Linux
services, detect failures, and troubleshoot
production service availability issues.

### 👨‍💻 Author
Lokendra Pandit
