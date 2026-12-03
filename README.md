
# network-stability-test

Automated 24-hour network stability and performance testing using iperf3 and ICMP.

## 1. Overview

This tool evaluates network stability, throughput, latency,
packet loss, and TCP retransmissions under different traffic
conditions.

It is designed for testing private 5G networks, wired Ethernet,
Wi-Fi, and other IP-based networks.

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

## 3. Requirements

- Linux-based server and client
- IP connectivity between both devices
- TCP port 5201 accessible on the server
- ICMP traffic permitted
- Synchronized system clocks
- Sufficient storage for log files

Install the required packages on both devices:

```bash
sudo apt update
sudo apt install -y iperf3 iputils-ping tmux wget
```

## 4. Network Verification

Identify the server IP address:

```bash
ip -br addr
```

From the client, verify connectivity:

```bash
ping -c 10 SERVER_IP
```

Verify that traffic uses the intended network interface:

```bash
ip route get SERVER_IP
```

Replace SERVER_IP with the actual server IPv4 address.

## 5. Running the Test

Download the following scripts from this repository:

- stability_server.sh
- stability_client.sh

### 5.1 Server

Make the server script executable:

```bash
chmod +x stability_server.sh
```

Start a tmux session:

```bash
tmux new -s stability_server
```

Run the script:

```bash
./stability_server.sh
```

Enter a unique test name when prompted.

Detach from tmux by pressing Ctrl+B, followed by D.

### 5.2 Client

Make the client script executable:

```bash
chmod +x stability_client.sh
```

Start a tmux session:

```bash
tmux new -s stability_client
```

Run the script:

```bash
./stability_client.sh
```

Enter:

- The same test name used on the server
- The server IPv4 address

Detach from tmux by pressing Ctrl+B, followed by D.

The test will run automatically.

## 6. Monitoring

Reconnect to the server session:

```bash
tmux attach -t stability_server
```

Reconnect to the client session:

```bash
tmux attach -t stability_client
```

Detaching from tmux does not stop the test.

Do not shut down, suspend, or restart either device
during the test.

## 7. Test Completion

The client script automatically finishes after the
scheduled test duration.

After the client has completed, reconnect to the server
tmux session and press Ctrl+C to stop the iperf3 server.

## 8. Output Files

Logs are stored in the following directory on each device:

```text
~/iperf3_logs/YYYY-MM-DD_TESTNAME/
```

The directory date is based on UTC.

### Server

- server.log

### Client

- client_UL_limited.log
- client_UL_unlimited.log
- client_DL_limited.log
- client_DL_unlimited.log
- icmp.log
- test_summary.log

Collect all seven files for subsequent analysis.

## 9. Exit Status

The test summary records the exit status of each TCP phase.

| Exit code | Description |
|---|---|
| 0 | Normal completion |
| 124 | Safety timeout reached |
| 137 | Process forcefully killed |
| Other | Unexpected termination |

An unsuccessful TCP phase is not automatically restarted.
The script waits for the next scheduled phase boundary.

ICMP monitoring runs independently of the TCP phases.

## 10. Short Validation Test

Before running a full 24-hour test on a new setup,
a shortened functional test is recommended.

Create a temporary copy of the client script:

```bash
cp stability_client.sh stability_client_validation.sh
```

Change the phase duration to 60 seconds:

```bash
sed -i 's/^PHASE_DURATION=21600$/PHASE_DURATION=60/' \
  stability_client_validation.sh
```

Run the validation script:

```bash
bash stability_client_validation.sh
```

This produces:

- Four 60-second phase windows
- 50 seconds of nominal TCP traffic per phase
- 10-second grace period per phase
- Four minutes of continuous ICMP monitoring

Use a unique test name for the validation test.

All four TCP phases should return exit code 0
and contain final sender and receiver statistics.

## 11. Analysis

The collected logs can be used to evaluate:

- Average, minimum, maximum, and P5 throughput
- TCP downtime and interruption duration
- TCP retransmissions
- ICMP packet loss
- Average, median, P95, and P99 latency
- Latency under network saturation
- Test completion and log integrity

Missing measurements must be distinguished from
confirmed zero-throughput intervals.

## 12. Important Notes

- Unlimited TCP traffic may saturate the network.
- Run tests in a controlled environment where possible.
- Use the same configuration for comparable test results.
- Record the network topology, hardware, software versions,
  and relevant configuration separately.
- The scripts collect raw measurements. Analysis and
  report generation are performed separately.

## 13. Validation Status

- Four-minute functional test: Verified
- Four-phase scheduling: Verified
- Graceful iperf3 termination: Verified
- Final TCP statistics: Generated
- Continuous ICMP monitoring: Verified
- Full 24-hour test with the updated script: Pending
