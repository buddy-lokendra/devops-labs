from collections import Counter

LOG_FILE = "application.log"

log_counts = Counter()

errors = []

print("===== APPLICATION LOG ANALYZER =====")

try:
    with open(LOG_FILE, "r") as file:

        for line in file:

            parts = line.strip().split(" ", 3)

            if len(parts) < 4:
                continue

            log_level = parts[2]

            log_counts[log_level] += 1

            if log_level in ["ERROR", "CRITICAL"]:
                errors.append(line.strip())

    print("\n===== LOG SUMMARY =====")

    for level in ["INFO", "WARNING", "ERROR", "CRITICAL"]:
        print(f"{level}: {log_counts[level]}")

    print("\n===== ERROR DETAILS =====")

    for error in errors:
        print(error)

except FileNotFoundError:
    print("ERROR: Log file not found!")
