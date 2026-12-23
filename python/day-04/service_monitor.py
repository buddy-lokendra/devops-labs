import subprocess
from datetime import datetime

# Services to monitor
services = [
    "sshd",
    "nginx",
    "docker",
    "postgresql"
]

print("================================")
print("    LINUX SERVICE MONITOR")
print("================================")

print("Time:", datetime.now())

for service in services:

    result = subprocess.run(
        ["systemctl", "is-active", service],
        capture_output=True,
        text=True
    )

    status = result.stdout.strip()

    if status == "active":
        print(f"[OK] {service} is running")

    else:
        print(f"[WARNING] {service} status: {status or 'unknown'}")

print("================================")
print("Service Monitoring Completed")
