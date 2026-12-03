# Standardized 24-Hour Network Stability Analysis

## 1. Objective

Analyze the attached network stability test logs, focusing on network reliability, throughput stability, latency, packet loss, and performance under different traffic conditions.

The analysis must follow the standardized methodology below to ensure comparability across different network configurations, hardware, and test runs.

Do not assign an overall pass/fail rating.

## 2. Test Setup

The following information will be provided manually with each test.

- Test name:
- Network type:
- Core:
- gNB:
- UE:
- Server:
- Client:
- Setup remarks:

If information is not provided, leave the corresponding field blank. Do not assume missing configuration details.

## 3. Input Files

The expected input consists of seven files:

- `server.log`
- `client_UL_limited.log`
- `client_UL_unlimited.log`
- `client_DL_limited.log`
- `client_DL_unlimited.log`
- `icmp.log`
- `test_summary.log`

Verify file availability, completeness, and consistency before performing the analysis.

## 4. Standard Test Configuration

| Phase | Direction | Target bitrate | Scheduled duration |
|---|---|---|---|
| 1 | Uplink | 12 Mbps | 6 hours |
| 2 | Uplink | Unlimited | 6 hours |
| 3 | Downlink | 12 Mbps | 6 hours |
| 4 | Downlink | Unlimited | 6 hours |

General configuration:

- Total scheduled duration: 24 hours
- Nominal active TCP duration per phase: 21,590 seconds
- Grace period per phase: 10 seconds
- TCP reporting interval: 1 second
- ICMP reporting interval: 200 ms
- ICMP monitoring duration: 24 hours
- Graph aggregation interval: 5 minutes
- Limited-throughput degradation threshold: 10 Mbps
- Automatic TCP reconnection: Disabled
- Timestamp reference: UTC

Use the actual configuration recorded in `test_summary.log` if it differs from the standard configuration. Explicitly report any deviations.

## 5. Data Validation

Before calculating results:

- Verify actual test start and end times.
- Verify the start, end, and duration of each phase.
- Check the exit status of each TCP phase.
- Verify the presence of final iperf3 sender and receiver statistics.
- Verify the presence of final ICMP statistics.
- Check for missing, duplicated, malformed, or overlapping measurement intervals.
- Compare client-side and server-side measurements.
- Identify unexpected termination and incomplete phases.
- Verify that all logs belong to the same test.
- Check for timestamp discrepancies between the server and client.

Distinguish between:

- Confirmed zero-throughput intervals
- Missing measurement intervals
- Scheduled grace periods
- Connection establishment periods
- Unexpected test termination

Scheduled grace periods must not count as downtime or missing measurements.

Do not interpret missing data or the period following an unexpected termination as confirmed downtime.

Report data integrity issues and explain their impact on the reliability of the results.

## 6. TCP Analysis Methodology

### 6.1 Measurement Sources

Always use receiver-side throughput as the primary source for throughput calculations.

| Direction | Throughput source | Retransmission source |
|---|---|---|
| Uplink | Server | Client |
| Downlink | Client | Server |

Use the corresponding sender-side data for TCP retransmissions.

Use final iperf3 summary statistics for cross-validation. Do not count summary rows as additional measurement intervals.

Normalize all throughput values to Mbps.

### 6.2 Throughput Metrics

Calculate separately for each TCP phase:

- Actual observed duration (hours)
- Completion status
- Measurement coverage (%)
- Average throughput (Mbps)
- Minimum throughput (Mbps)
- Maximum throughput (Mbps)
- P5 throughput (Mbps)
- Total received data (GB)
- Time below 10 Mbps (seconds, limited phases only)
- Time below 10 Mbps (%, limited phases only)

Calculate average throughput using transferred data and actual measured duration where available.

Use duration-weighted calculations when reporting intervals differ in length.

### 6.3 TCP Downtime

Define downtime as a confirmed receiver-side throughput of exactly 0 Mbps.

Calculate separately for each phase:

- Total confirmed downtime (seconds)
- Downtime (%)
- Number of downtime events
- Longest continuous downtime event (seconds)

Use actual valid observed measurement duration as the denominator.

Consecutive zero-throughput intervals constitute one downtime event.

Missing intervals must not be assumed to be zero-throughput intervals or used to connect separate downtime events.

### 6.4 TCP Retransmissions

Calculate separately for each phase:

- Total TCP retransmissions
- TCP retransmissions per observed hour
- TCP retransmissions per GB of sender-side transferred data

Do not interpret TCP retransmissions as a direct measurement of network packet loss.

## 7. ICMP Analysis Methodology

Analyze ICMP measurements for the complete test and separately for each of the four scheduled phase windows.

Calculate:

- Actual observed duration
- Packets transmitted
- Unique packets received
- Packets lost
- Packet loss (%)
- Minimum RTT (ms)
- Average RTT (ms)
- Median RTT (ms)
- P95 RTT (ms)
- P99 RTT (ms)
- Maximum RTT (ms)
- RTT standard deviation (ms)
- Number of packet loss events
- Longest consecutive missing-reply sequence
- Estimated longest interruption (seconds)

### ICMP Packet Loss Rules

- Use unique ICMP sequence numbers.
- Account for sequence-number rollover.
- Identify duplicate and delayed replies.
- Do not interpret an outstanding reply notification generated by `ping -O` as confirmed packet loss.
- Cross-check calculated packet loss against the final ping summary.
- If the final summary is missing, calculate packet loss only within the verifiable observed sequence range and explicitly state the limitation.
- Do not estimate packet loss from the nominal reporting interval alone.

Consecutive missing ICMP sequence numbers constitute one packet loss event.

Estimate interruption duration using the number of consecutive missing replies multiplied by the nominal ICMP interval.

Clearly identify this value as an estimate rather than an exact measured outage duration.

## 8. Deliverable 1 — Uplink Stability Graph (.png)

Generate one high-resolution PNG containing eight panels arranged in four rows and two columns.

Left column: Limited uplink.

Right column: Unlimited uplink.

| Row | Metric |
|---|---|
| 1 | Minimum throughput per 5 minutes |
| 2 | Average throughput per 5 minutes |
| 3 | Confirmed TCP downtime per 5 minutes |
| 4 | TCP retransmissions per 5 minutes |

Use elapsed phase time in hours for the X-axis.

Fixed Y-axis ranges:

| Metric | Limited UL | Unlimited UL |
|---|---|---|
| Minimum throughput | 0–15 Mbps | 0–100 Mbps |
| Average throughput | 0–15 Mbps | 0–100 Mbps |
| TCP downtime | 0–300 seconds | 0–300 seconds |
| TCP retransmissions | 0–1,000 | 0–1,000 |

Include horizontal reference lines at 12 Mbps and 10 Mbps in the limited-throughput panels.

Highlight confirmed zero-throughput intervals and distinguish missing measurements from zero values.

## 9. Deliverable 2 — Downlink Stability Graph (.png)

Generate one high-resolution PNG using the same structure as the uplink graph.

Left column: Limited downlink.

Right column: Unlimited downlink.

Fixed Y-axis ranges:

| Metric | Limited DL | Unlimited DL |
|---|---|---|
| Minimum throughput | 0–15 Mbps | 0–500 Mbps |
| Average throughput | 0–15 Mbps | 0–500 Mbps |
| TCP downtime | 0–300 seconds | 0–300 seconds |
| TCP retransmissions | 0–1,000 | 0–1,000 |

Include horizontal reference lines at 12 Mbps and 10 Mbps in the limited-throughput panels.

## 10. Deliverable 3 — ICMP Stability Graph (.png)

Generate one high-resolution PNG containing three vertically aligned graphs with a shared X-axis.

Use elapsed test time in hours, from 0 to 24 hours.

### Top Graph — RTT per 5 Minutes

Display:

- Median RTT
- P95 RTT
- P99 RTT
- Maximum RTT

Fixed Y-axis: 0–100 ms.

### Middle Graph — Packet Loss per 5 Minutes

Display ICMP packet loss as a percentage of packets transmitted within each window.

Fixed Y-axis: 0–100%.

### Bottom Graph — Longest ICMP Interruption per 5 Minutes

Display the estimated longest consecutive packet loss duration within each window.

Fixed Y-axis: 0–60 seconds.

Include vertical phase boundaries at 6, 12, and 18 hours and label the corresponding TCP traffic conditions.

Use actual phase boundaries if the recorded test configuration differs from the standard configuration.

## 11. General Graph Requirements

Apply the following requirements to all graphs:

- Minimum resolution: 300 DPI
- White background
- Consistent visual formatting across test runs
- Clear titles, axis labels, units, and legends
- German number formatting
- Fixed Y-axis ranges as specified
- Consistent 5-minute aggregation windows
- Visible distinction between missing data and confirmed zero values
- Visible indication of values exceeding the fixed Y-axis range
- No interpolation across missing measurement intervals

Values exceeding the fixed Y-axis range must not be excluded or capped in the underlying calculations.

If a measurement exceeds the displayed range, indicate the overflow and provide the actual maximum value.

For incomplete tests, retain the scheduled X-axis range and visibly distinguish unobserved periods.

## 12. Deliverable 4 — Standardized Excel Results (.xlsx)

Generate one Excel workbook containing exactly one data row per test.

Use a consistent column structure and column order to allow results from multiple tests to be consolidated into a master comparison spreadsheet.

### General Information

- Test name
- Test date
- Network type
- Core
- gNB
- UE
- Server
- Client
- Setup remarks
- Planned duration (h)
- Actual duration (h)
- Completion status
- Data integrity remarks

### TCP Results

Create the following column group separately for UL Limited, UL Unlimited, DL Limited, and DL Unlimited.

- Actual duration (h)
- Completion status
- Exit code
- Measurement coverage (%)
- Average throughput (Mbps)
- Minimum throughput (Mbps)
- Maximum throughput (Mbps)
- P5 throughput (Mbps)
- Received data (GB)
- Time below 10 Mbps (s)
- Time below 10 Mbps (%)
- Total downtime (s)
- Downtime (%)
- Number of downtime events
- Longest downtime event (s)
- Total TCP retransmissions
- TCP retransmissions per hour
- TCP retransmissions per GB
- Unexpected termination

Leave the below-threshold fields blank for unlimited phases.

### ICMP Results

Create the following column group for the overall test and each of the four TCP phase windows.

- Actual duration (h)
- Packets transmitted
- Packets received
- Packets lost
- Packet loss (%)
- Minimum RTT (ms)
- Average RTT (ms)
- Median RTT (ms)
- P95 RTT (ms)
- P99 RTT (ms)
- Maximum RTT (ms)
- RTT standard deviation (ms)
- Number of packet loss events
- Longest consecutive missing-reply sequence
- Estimated longest interruption (s)

### Excel Formatting Requirements

- Store numerical measurements as numeric cells, not text.
- Use appropriate number formats and units.
- Use consistent precision across all test runs.
- Freeze header rows and identification columns.
- Enable filtering.
- Visually distinguish the TCP and ICMP column groups.
- Leave unavailable or inconclusive measurements blank.
- Use zero only when zero has been confirmed.
- Do not assign pass/fail ratings.

## 13. Deliverable 5 — Brief Test Summary

Provide a concise summary directly in the chat.

Include:

### Test Execution

- Planned and actual duration
- Completion status of all four TCP phases
- ICMP completion status
- Data integrity issues

### TCP Performance

Provide a comparison table containing:

- Average throughput
- Minimum throughput
- P5 throughput
- Confirmed downtime
- Longest downtime event
- Total TCP retransmissions

### ICMP Performance

Provide a comparison table containing the overall results and results per phase:

- Average RTT
- P95 RTT
- P99 RTT
- Maximum RTT
- Packet loss
- Estimated longest interruption

### Key Observations

Briefly describe:

- Overall connection stability
- Significant throughput degradation
- Confirmed interruptions
- Retransmission patterns
- Latency changes under limited and unlimited traffic
- Differences between uplink and downlink
- Potential client/server measurement discrepancies

Clearly distinguish measured observations from possible explanations.

Do not speculate about root causes without supporting evidence.

## 14. Final Output

Provide:

1. Uplink stability graph (.png)
2. Downlink stability graph (.png)
3. ICMP stability graph (.png)
4. Standardized Excel results (.xlsx)
5. Brief test summary in the chat

Use the test name in all generated filenames.

Verify all generated files before delivery.

Do not fabricate measurements, silently correct inconsistent data, or substitute missing values with zero.

Prioritize accuracy, reproducibility, and comparability over presenting favorable results.
