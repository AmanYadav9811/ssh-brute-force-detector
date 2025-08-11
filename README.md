# ssh-brute-force-detector
SSH Brute Force Detector A simple Bash script for Kali Linux that monitors and detects SSH brute force login attempts by analyzing failed login attempts in system logs. It alerts when an IP address exceeds a specified threshold of failed SSH login tries, helping to identify potential unauthorized access attempts.
CODE:
Setup Commands Explained
Step	Command	Description
1	sudo apt update	Update the package lists to get information on the newest versions of packages and their dependencies.
2	sudo apt install openssh-server -y	Install the OpenSSH server to enable SSH access to your machine. The -y flag automatically answers 'yes' to prompts.
3	sudo systemctl enable ssh	Enable SSH service to start automatically at boot.
4	sudo systemctl start ssh	Start the SSH service immediately.
5	sudo systemctl status ssh	Check the status of the SSH service to confirm it is running.
6	sudo adduser teestuser	Create a new user named teestuser for SSH login testing. Follow prompts to set the password and user info.
7	ssh teestuser@localhost	Test SSH connection locally on the same machine using the new user.
8	ssh teestuser@192.168.16.1**	Test SSH connection remotely to your machine’s IP address (replace with actual IP).
9	ssh teestuser@localhost	Reconnect locally as needed.
10	exit	Exit SSH session when finished. Repeat as needed for multiple sessions.
11	sudo journalctl -u ssh.service --since "1 hour ago" | grep "Failed password"	Query SSH service logs for failed login attempts in the last hour. Helps identify brute force attempts.

The Detection Script
Save the following script as ssh_fail_detect.sh:

bash
Copy code
#!/bin/bash

# Threshold for failed attempts to trigger an alert
THRESHOLD=3

echo "[+] Checking for failed SSH login attempts in the last 1 hour..."

# Get failed password attempts from journal logs for ssh.service within the last hour
# Extract the IP address (4th last field), count occurrences per IP, and sort descending
sudo journalctl -u ssh.service --since "1 hour ago" | grep "Failed password" | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | while read COUNT IP
do
    # Alert if the number of failed attempts exceeds or equals the threshold
    if [ "$COUNT" -ge "$THRESHOLD" ]; then
        echo "[ALERT] $IP has $COUNT failed SSH login attempts!"
    fi
done
Explanation of the Script
Line	Code	Explanation
1	#!/bin/bash	Specifies the script should be run with the Bash shell.
3	THRESHOLD=3	Sets the number of failed attempts to trigger an alert. You can adjust this as needed.
5	echo "[+] Checking..."	Prints a status message to the console.
8-12	The big command pipeline:	
-	sudo journalctl -u ssh.service --since "1 hour ago"	Fetches SSH service logs from the last hour.
-	grep "Failed password"	Filters logs to only include failed SSH password attempts.
-	awk '{print $(NF-3)}'	Extracts the IP address field from each log line (the 4th field from the end).
-	sort	Sorts IP addresses to prepare for counting.
-	uniq -c	Counts how many times each IP address appears.
-	sort -nr	Sorts the counts numerically in descending order (highest first).
-	while read COUNT IP; do ... done	Reads each line of count and IP, then performs actions inside the loop.
13-16	if [ "$COUNT" -ge "$THRESHOLD" ]; then echo "[ALERT] ..."; fi	Checks if count meets/exceeds threshold and prints an alert if yes.

How to Run the Script
Save the script as ssh_fail_detect.sh.

Make it executable:

bash
Copy code
chmod +x ssh_fail_detect.sh
Run the script:

bash
Copy code
./ssh_fail_detect.sh
