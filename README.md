
# network-stability-test

Automated 24-hour network stability and performance testing using iperf3 and ICMP.

## 1. Overview

This tool evaluates network stability, throughput, latency,
packet loss, and TCP retransmissions under different traffic
conditions.

It is designed for testing:

- Private 5G networks
- Wired Ethernet
- Wi-Fi
- VPN and tunneling solutions
- Multipath and redundant network solutions
- Other IP-based networks

The objective is to evaluate network reliability and
performance under different traffic loads using a
standardized and reproducible methodology.

## 2. Test Configuration

The default test consists of four consecutive TCP phases
and continuous ICMP monitoring.

| Phase | Direction | Target bitrate | Scheduled duration |
|---|---|---|---|
| 1 | Uplink | 12 Mbps | 6 hours |
| 2 | Uplink | Unlimited | 6 hours |
| 3 | Downlink | 12 Mbps | 6 hours |
| 4 | Downlink | Unlimited | 6 hours |

### General Parameters

| Parameter | Default value |
|---|---|
| Total test duration | 24 hours |
| Protocol | TCP and ICMP |
| TCP reporting interval | 1 second |
| ICMP reporting interval | 200 ms |
| ICMP duration | 24 hours |
| TCP server port | 5201 |
| Grace period per phase | 10 seconds |
| Automatic reconnection | Disabled |
| Log timestamps | UTC |

Each TCP phase reserves a 10-second grace period for
graceful iperf3 termination and final statistics exchange.

The nominal active TCP duration per phase is therefore
5 hours, 59 minutes, and 50 seconds.

Scheduled grace periods must not be classified as
network downtime.

ICMP monitoring continues throughout the entire test,
including the grace periods between TCP phases.

## 3. Requirements

### System Requirements

- Linux-based server and client
- IPv4 connectivity between both devices
- TCP port 5201 accessible on the server
- ICMP traffic permitted
- Synchronized system clocks
- Sufficient storage for log files
- Stable power supply

### Install Dependencies

Run the following commands on both the server and client.

For Ubuntu, Debian, and compatible Linux distributions:

```bash
sudo apt update
sudo apt install -y iperf3 iputils-ping tmux git
```

Verify the installation:

```bash
iperf3 --version
ping -V
tmux -V
git --version
```

## 4. Download the Repository

Download the entire repository on both the server and client.

Open a terminal and run:

```bash
cd ~
git clone https://github.com/andrumhd/network-stability-test.git
cd network-stability-test
```

Make both scripts executable:

```bash
chmod +x stability_server.sh stability_client.sh
```

Verify the downloaded files:

```bash
ls -lha
```

### Repository Structure

```text
network-stability-test/
├── README.md
├── ANALYSIS_PROMPT.md
├── stability_server.sh
├── stability_client.sh
├── .gitignore
└── results/
```

| File | Description |
|---|---|
| README.md | Installation and execution guide |
| ANALYSIS_PROMPT.md | Standardized log analysis methodology |
| stability_server.sh | Server-side measurement script |
| stability_client.sh | Client-side automated test script |
| .gitignore | Excludes local results and temporary validation scripts from Git |
| results/ | Local measurement logs, created automatically when a test starts |

The results directory is not part of the tracked repository. It is
created beside the scripts on each device when a test starts.

### 4.1 Updating an Existing Installation

If the repository has already been downloaded, update it
instead of cloning it again.

```bash
cd ~/network-stability-test
git pull
chmod +x stability_server.sh stability_client.sh
```

Always ensure that both devices are using the intended
script version before starting a test.

To check the current Git commit:

```bash
git rev-parse --short HEAD
```

Record the commit identifier for reproducibility.

If the repository is private, GitHub authentication
is required to clone or update it.

## 5. Network Verification

Verify network connectivity before starting the test.

### 5.1 Identify the Server IP Address

On the server:

```bash
ip -br addr
```

Identify the IPv4 address of the interface that will
be used for the test.

### 5.2 Verify Connectivity

On the client:

```bash
ping -c 10 SERVER_IP
```

Replace SERVER_IP with the actual server IPv4 address.

Example:

```bash
ping -c 10 10.254.242.74
```

### 5.3 Verify Network Routing

On the client:

```bash
ip route get SERVER_IP
```

Verify that the traffic uses the intended network
interface and source IP address.

This is particularly important when testing devices
with multiple network interfaces, such as Ethernet,
Wi-Fi, and 5G.

## 6. Running the Test

Always start the server before starting the client.

### 6.1 Start the Server

Navigate to the repository:

```bash
cd ~/network-stability-test
```

Create a tmux session:

```bash
tmux new -s stability_server
```

Run the server script:

```bash
./stability_server.sh
```

Enter a unique test name when prompted.

Example:

```text
open5gs_moso_TC78_test1
```

The iperf3 server will start listening on TCP port 5201
and automatically record the server-side measurements.

Detach from tmux by pressing:

```text
Ctrl+B, followed by D
```

The server will continue running in the background.

### 6.2 Start the Client

Navigate to the repository:

```bash
cd ~/network-stability-test
```

Create a tmux session:

```bash
tmux new -s stability_client
```

Run the client script:

```bash
./stability_client.sh
```

Enter the following information when prompted:

- The same test name used on the server
- The server IPv4 address

Example:

```text
Test name: open5gs_moso_TC78_test1
Server IPv4 address: 10.254.242.74
```

The client will automatically execute all four TCP phases
and continuous ICMP monitoring.

Detach from tmux by pressing:

```text
Ctrl+B, followed by D
```

The test will continue running in the background.

## 7. Monitoring the Test

### 7.1 Monitor the Server

Reconnect to the server tmux session:

```bash
tmux attach -t stability_server
```

### 7.2 Monitor the Client

Reconnect to the client tmux session:

```bash
tmux attach -t stability_client
```

The client session displays the current test phase
and execution status.

### 7.3 Monitor the Log Files

List available test directories:

```bash
ls -lh ~/network-stability-test/results/
```

Monitor the test summary:

```bash
tail -f ~/network-stability-test/results/YYYY-MM-DD_TESTNAME/test_summary.log
```

Monitor ICMP measurements:

```bash
tail -f ~/network-stability-test/results/YYYY-MM-DD_TESTNAME/icmp.log
```

Monitor a TCP measurement:

```bash
tail -f ~/network-stability-test/results/YYYY-MM-DD_TESTNAME/client_UL_limited.log
```

Replace YYYY-MM-DD_TESTNAME with the actual test directory.

Press Ctrl+C to stop monitoring a log file with tail.
This does not stop the measurement itself.

### 7.4 Important

- Detaching from tmux does not stop the test.
- Disconnecting an SSH session does not stop the test
  while the tmux session remains active.
- Do not shut down, suspend, or restart either device.
- Do not modify the network configuration during the test
  unless this is part of the planned test scenario.

## 8. Test Completion

The client script automatically finishes after the
scheduled test duration under normal operating conditions.

Reconnect to the client session to verify completion:

```bash
tmux attach -t stability_client
```

If the tmux session is no longer available, check
the test_summary.log file directly.

After the client has completed, reconnect to the
server session:

```bash
tmux attach -t stability_server
```

Press Ctrl+C to stop the iperf3 server.

Do not stop the server before the client has completed
all four TCP phases.

## 9. Output Files

Logs are automatically stored in the following directory
on each device:

```text
~/network-stability-test/results/YYYY-MM-DD_TESTNAME/
```

The results directory is created automatically beside the scripts,
regardless of the current working directory. The path above assumes
the repository was cloned into the home directory.

The directory date is based on UTC at script startup.

If the server and client are started on different UTC dates,
their directory dates may differ.

### 9.1 Server Output

```text
server.log
```

### 9.2 Client Output

```text
client_UL_limited.log
client_UL_unlimited.log
client_DL_limited.log
client_DL_unlimited.log
icmp.log
test_summary.log
```

### 9.3 Complete Test Dataset

Collect all seven files from the server and client.

```text
YYYY-MM-DD_TESTNAME/
├── server.log
├── client_UL_limited.log
├── client_UL_unlimited.log
├── client_DL_limited.log
├── client_DL_unlimited.log
├── icmp.log
└── test_summary.log
```

Keep the original filenames unchanged. The server and client each
create their own local test directory. Combine copies of the logs
into one dataset for analysis; do not overwrite the original logs.

If both scripts run from the same repository on the same machine,
use separate repository copies to avoid a test-directory collision.

Store each test dataset in a separate directory.

The scripts will not overwrite an existing test directory.
Use a unique test name for every test run.

### 9.4 Local Results and Git Protection

The repository must contain a `.gitignore` file with:

```gitignore
/results/
/stability_client_validation.sh
```

This excludes untracked local results and temporary validation scripts
from normal Git operations. It does not remove files already tracked by Git.
Do not force-add measurement logs or publish confidential results.

### 9.5 Migrating Existing Results (Optional)

If previous tests are stored in the old `~/iperf3_logs/` directory,
stop any active tests before migrating them. Run on each device:

```bash
mkdir -p ~/network-stability-test/results
mv -n ~/iperf3_logs/* ~/network-stability-test/results/
```

Skip this step if the old directory does not exist or is empty.
The command does not overwrite existing destination entries. Check for
remaining files in the old directory and resolve any name conflicts manually.

## 10. Exit Status and Error Handling

The test summary records the exit status of each TCP phase.

| Exit code | Description |
|---|---|
| 0 | Normal completion |
| 124 | Safety timeout reached |
| 137 | Process forcefully killed |
| Other | Unexpected termination |

An unsuccessful TCP phase is not automatically restarted.

If a TCP phase terminates prematurely, the script waits
for the next scheduled phase boundary.

ICMP monitoring runs independently of the TCP phases.

A successful TCP phase should contain:

- The expected measurement intervals
- Final sender statistics
- Final receiver statistics
- Normal completion with exit code 0

An incomplete phase must be identified during analysis.

Missing measurements must not automatically be
classified as confirmed network downtime.

## 11. Short Validation Test

Before running a full 24-hour test on a new setup,
a shortened functional test is recommended.

Start the server normally using the server script.

On the client, navigate to the repository:

```bash
cd ~/network-stability-test
```

Create a temporary copy of the client script:

```bash
cp stability_client.sh stability_client_validation.sh
```

Change the phase duration to 60 seconds:

```bash
sed -i 's/^PHASE_DURATION=21600$/PHASE_DURATION=60/' \
  stability_client_validation.sh
```

Verify the modified configuration:

```bash
grep '^PHASE_DURATION=' stability_client_validation.sh
```

The expected output is:

```text
PHASE_DURATION=60
```

Run the validation script:

```bash
bash stability_client_validation.sh
```

This produces:

| Parameter | Validation configuration |
|---|---|
| Total duration | 4 minutes |
| Number of TCP phases | 4 |
| Scheduled duration per phase | 60 seconds |
| Nominal TCP duration per phase | 50 seconds |
| Grace period per phase | 10 seconds |
| ICMP duration | 4 minutes |

Use a unique test name for the validation test.

### Validation Checklist

- All four TCP phases are executed.
- All four TCP phases return exit code 0.
- Final sender and receiver statistics are available.
- ICMP monitoring completes.
- Final ICMP statistics are available.
- All seven expected log files are generated in the local results directories.
- Git ignores the results directory (`git check-ignore results/`).
- Phase scheduling is correct.

After validation, use the original stability_client.sh
for the full 24-hour test.

The original client script remains unchanged.

## 12. Custom Test Configuration

The main test parameters are defined at the beginning
of stability_client.sh.

```bash
PHASE_DURATION=21600
TOTAL_DURATION=$((4 * PHASE_DURATION))
GRACE_PERIOD=10
TCP_INTERVAL=1
ICMP_INTERVAL=0.2
LIMITED_BITRATE=12M
PORT=5201
```

| Parameter | Description |
|---|---|
| PHASE_DURATION | Scheduled duration of each TCP phase in seconds |
| TOTAL_DURATION | Total scheduled duration of all four phases |
| GRACE_PERIOD | Reserved time for graceful TCP termination |
| TCP_INTERVAL | TCP reporting interval in seconds |
| ICMP_INTERVAL | ICMP reporting interval in seconds |
| LIMITED_BITRATE | Target bitrate for limited TCP phases |
| PORT | iperf3 server port |

The total test duration is automatically calculated
from the phase duration.

If the TCP port is changed, update the server script
and firewall configuration accordingly.

Use the default configuration for standardized
comparison tests.

Document all configuration changes when performing
custom tests.

## 13. Analysis and Reporting

The scripts collect raw measurement data.

Analysis and report generation are performed separately
using the standardized methodology defined in:

[ANALYSIS_PROMPT.md](ANALYSIS_PROMPT.md)

### 13.1 Analysis Procedure

1. Collect all seven log files.
2. Open ANALYSIS_PROMPT.md.
3. Copy the complete analysis prompt into an AI analysis tool
   that supports file uploads and data processing.
4. Provide the test setup information.
5. Upload all seven log files.
6. Generate and verify the analysis deliverables.

Only upload logs to external analysis tools if permitted
by the applicable data protection and company policies.

### 13.2 Test Setup Information

Provide the following information with each test,
where applicable:

- Test name
- Network type
- Core
- gNB
- UE
- Server
- Client
- Hardware and software versions
- Network topology
- Script version or Git commit identifier
- Setup remarks

### 13.3 Analysis Metrics

The standardized analysis includes:

#### TCP

- Average throughput
- Minimum and maximum throughput
- P5 throughput
- Measurement coverage
- Time below the limited-throughput threshold
- Confirmed TCP downtime
- Number and duration of downtime events
- TCP retransmissions
- TCP retransmissions per hour
- TCP retransmissions per GB

#### ICMP

- Packets transmitted and received
- Packet loss
- Average, minimum, and maximum RTT
- Median RTT
- P95 and P99 RTT
- RTT standard deviation
- Number of packet loss events
- Estimated longest interruption
- Latency under different traffic conditions

### 13.4 Expected Analysis Deliverables

| Deliverable | Format |
|---|---|
| Uplink stability graph | PNG |
| Downlink stability graph | PNG |
| ICMP stability graph | PNG |
| Standardized test results | XLSX |
| Brief test summary | Text |

The Excel results contain one data row per test,
allowing multiple test results to be consolidated
into a master comparison spreadsheet.

### 13.5 Analysis Principles

- Use receiver-side data for throughput calculations.
- Use sender-side data for TCP retransmissions.
- Distinguish missing measurements from confirmed zero throughput.
- Exclude scheduled grace periods from downtime calculations.
- Do not interpret TCP retransmissions as direct packet loss.
- Do not interpret outstanding ICMP replies as confirmed packet loss.
- Clearly identify incomplete tests and data integrity issues.
- Do not substitute unavailable measurements with zero.
- Do not assign an overall pass/fail rating.

Refer to ANALYSIS_PROMPT.md for the complete methodology,
calculation rules, graph specifications, and Excel structure.

## 14. Important Notes

- Unlimited TCP traffic may saturate the network.
- Run tests in a controlled environment where possible.
- Ensure sufficient storage is available on both devices.
- Use synchronized system clocks for accurate log correlation.
- Use the same test configuration for comparable results.
- Record all relevant hardware and software configurations.
- Document intentional network changes during the test.
- Use unique test names to prevent directory conflicts.
- Keep the original raw logs for future verification.
- Do not publish confidential network information or test logs
  in a public repository.

## 15. Validation Status

| Validation | Status |
|---|---|
| Four-minute functional test | Verified |
| Four-phase scheduling | Verified |
| Graceful iperf3 termination | Verified |
| Final TCP statistics | Verified |
| Continuous ICMP monitoring | Verified |
| Log file generation (previous output directory) | Verified |
| New results directory and Git exclusion | Pending |
| Full 24-hour test with updated script | Pending |

The shortened functional test has been completed successfully.

Validation of the new results directory and Git exclusion, as well as
full-duration validation of the updated script, is still pending.
