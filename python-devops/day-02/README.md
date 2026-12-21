# Day 02 - Python for DevOps 🐍

## Project: Linux Server Health Monitoring

### 🎯 Objective
Monitor Linux server resources using Python and generate
warnings when resource utilization exceeds defined thresholds.

### 🛠️ Technologies Used
- Python 3
- Linux
- psutil Library

### 🚀 Features
- CPU Usage Monitoring
- RAM Usage Monitoring
- Disk Usage Monitoring
- Threshold-Based Warnings
- Server Health Report with Timestamp

### 📁 Project Structure
day-02/
├── server_monitor.py
└── README.md

### ⚙️ Installation

Create and activate a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install dependencies:

```bash
pip install psutil
```

### ▶️ How to Run

```bash
python server_monitor.py
```

### 📊 Monitoring Thresholds

| Resource | Threshold |
|----------|-----------|
| CPU      | 80%       |
| RAM      | 85%       |
| Disk     | 90%       |

### 📚 Concepts Learned
- Python psutil Library
- CPU, RAM and Disk Monitoring
- Conditional Statements
- Threshold-Based Monitoring
- System Resource Utilization

### 💼 Real-World DevOps Use
This script helps DevOps engineers monitor Linux server
resources, identify high utilization, and reduce manual
monitoring efforts.

### 👨‍💻 Author
Lokendra Pandit
