# Day 05 - Python for DevOps 🐍

## Project: Automated Linux Service Monitoring

### 🎯 Objective
Automate Linux service monitoring using Python,
logging, and Cron to detect service failures
and maintain monitoring history.

### 🛠️ Technologies Used
- Python 3
- Linux
- subprocess Module
- logging Module
- Cron Scheduler
- systemd

### 🚀 Features
- Monitor multiple Linux services
- Detect inactive services
- Generate warning messages
- Save monitoring results to log files
- Automatically execute monitoring using Cron
- Maintain timestamped monitoring history

### 📁 Project Structure
day-05/
├── auto_monitor.py
├── service_monitor.log
└── README.md

### ▶️ How to Run

```bash
python3 auto_monitor.py
```

### ⚙️ Cron Automation

Run the monitoring script every 5 minutes:

```cron
*/5 * * * * /usr/bin/python3 /home*lok*ndra/python-devops/day-05/auto_mon*tor.py
```

Update*the Python executable*and script paths
according to your*Linux environment.

### 📊 Sample *utput

```text
[OK] ssh* is running
[WARNING] nginx status* inactive
[OK] docker is running
[WARNING] postgresql status: inactiv*
```

### 📚 Concepts Learned
- Py*hon subprocess Module
- Python*logging Module
- Linux*Cron Jobs
- Automated Service*Monitoring
- Error Handling
- Time*tamped Logging

### 💼 Real-World *evOps Use
This project*helps DevOps engineers automate
Li*ux service monitoring, detect serv*ce*failures,
and maintain logs for tr*ubleshooting and
incident investig*tion.

### 👨‍*� Author
Lokendra Pandit
