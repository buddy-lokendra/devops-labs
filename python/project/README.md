# Python Log Analyzer

A small command-line utility for quickly checking a text log file. It counts lines with standard severity labels (`CRITICAL`, `ERROR`, `WARNING`/`WARN`, `INFO`, `DEBUG`) and lists the most frequent IPv4 addresses.

## Run

Requires Python 3.9 or newer. No third-party packages are needed.

```bash
python log_analyzer.py sample.log
```

Analyze your own log and show the top 10 IP addresses:

```bash
python log_analyzer.py /var/log/my-app.log --top 10
```

Get machine-readable JSON:

```bash
python log_analyzer.py sample.log --json
```

The analyzer reads plain text as UTF-8 and replaces invalid characters, so it can handle logs containing mixed encodings. Severity matching is case-insensitive and counts at most one severity per line.
