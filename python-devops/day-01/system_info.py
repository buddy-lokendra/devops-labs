import subprocess

print("===== Linux System Information =====")

commands = {
	"Hostname" :  ["hostname"],
	"Current User" : ["whoami"],
	"Operating System" : ["uname","-a"],
	"System Uptime" : ["uptime"],
	"CPU Information" : ["lscpu"]
}

for name, command in commands.items():
	print(f"\n===== {name} =====")

	result  = subprocess.run(
		command,
		capture_output=True,
		text=True
	)

	if result.returncode == 0:
		print(result.stdout)
	else:
		print("Error:", result.stderr)
