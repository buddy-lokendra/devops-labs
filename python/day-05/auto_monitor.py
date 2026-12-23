import subprocess
import logging
from datetime import datetime
from pathlib import Path

# Project directory
BASE_DIR = Path(__file__).resolve().parent

# Log file
LOG_FILE = BASE_DIR / "service_monitor.log"

# Services to monitor
SERVICES = [
    "sshd",
    "nginx",
    "docker",
    "postgresql"
]

# Logging configuration
logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)


def check_service(service):

    try:
        result = subprocess.run(
            ["systemctl", "is-active", service],
            capture_output=True,
            text=True,
            timeout=10
        )

        status = result.stdout.strip()

        if status == "active":

            message = f"{service} is running"

            print("[OK]", message)

            logging.info(message)

        else:

            message = f"{service} status: {status or 'unknown'}"

            print("[WARNING]", message)

            logging.warning(message)

    except subprocess.TimeoutExpired:

        message = f"{service} status check timed out"

        print("[ERROR]", message)

        logging.error(message)

    except OSError as error:

        message = f"{service} monitoring failed: {error}"

        print("[ERROR]", message)

        logging.error(message)


def main():

    print("================================")
    print(" AUTOMATED SERVICE MONITOR")
    print("================================")

    print("Time:", datetime.now())

    for service in SERVICES:
        check_service(service)

    print("================================")
    print("Monitoring Completed")


if __name__ == "__main__":
    main()
