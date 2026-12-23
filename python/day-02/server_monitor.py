import psutil
from datetime import datetime

CPU_THRESHOLD = 80
RAM_THRESHOLD = 85
DISK_THRESHOLD = 90

print("================================")
print("   LINUX SERVER HEALTH REPORT")
print("================================")

print("Time:", datetime.now())

# CPU Monitoring
cpu = psutil.cpu_percent(interval=1)

print(f"\nCPU Usage: {cpu}%")

if cpu > CPU_THRESHOLD:
    print("WARNING: High CPU Usage!")
else:
    print("CPU Status: Healthy")


# RAM Monitoring
ram = psutil.virtual_memory()

print(f"\nRAM Usage: {ram.percent}%")

if ram.percent > RAM_THRESHOLD:
    print("WARNING: High RAM Usage!")
else:
    print("RAM Status: Healthy")


# Disk Monitoring
disk = psutil.disk_usage("/")

print(f"\nDisk Usage: {disk.percent}%")

if disk.percent > DISK_THRESHOLD:
    print("WARNING: High Disk Usage!")
else:
    print("Disk Status: Healthy")


print("\n================================")
print("Monitoring Completed")
print("================================")
