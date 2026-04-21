# SDN Mininet Based Simulation – Orange Problem

## Problem Statement
This project implements an SDN-based solution using Mininet and an OpenFlow controller to demonstrate controller-switch interaction, match-action flow rules, and network behavior observation.

The project is built as a custom Mininet topology with a POX controller and demonstrates:
- Flow entry retrieval.
- Display of rule details.
- Identification of active vs unused rules.
- Dynamic flow-table updates based on traffic.
- Ping and iperf-based validation.

## Objectives
- Build a custom Mininet topology.
- Connect it to a POX controller.
- Install explicit flow rules using OpenFlow.
- Handle packet-in events in the controller.
- Demonstrate functional behavior using ping and iperf.
- Show flow-table changes and packet counters.
- Provide proof of execution with logs and screenshots.

## Project Structure
```text
orange/
├── controller.py
├── topo.py
├── run.sh
├── README.md
├── screenshots/
└── logs/
```

## Topology Overview
The topology used in this project contains:
- 2 switches: `s1`, `s2`
- 4 hosts: `h1`, `h2`, `h3`, `h4`
- Links:
  - `h1` and `h2` connected to `s1`
  - `h3` and `h4` connected to `s2`
  - `s1` connected to `s2`

This topology is simple enough to debug, but still shows multi-switch SDN behavior and flow installation clearly.

## Controller Logic
The controller:
- listens for switch connection events,
- handles `PacketIn` events,
- learns source MAC addresses,
- forwards traffic using match-action rules,
- installs flow entries for known traffic,
- logs rule activity in the controller output.

This allows the switch to forward repeated traffic directly from its flow table after the first packet is processed.

## Setup Instructions

### 1. Install prerequisites
On WSL Ubuntu, make sure Mininet, Open vSwitch, and POX are available.

### 2. Clone POX
```bash
cd ~
git clone https://github.com/noxrepo/pox.git
```

### 3. Place the controller module
Copy the custom controller file into:
```bash
~/pox/ext/orange_pox.py
```

### 4. Start the POX controller
```bash
cd ~/pox
python3.9 ./pox.py log.level --DEBUG openflow.of_01 orange_pox
```

### 5. Start Mininet
Open a second terminal:
```bash
cd ~/orange
sudo mn -c
sudo mn --custom topo.py --topo orangetopo --controller remote,ip=127.0.0.1,port=6633 --switch ovsk
```

## Execution Steps

### Step 1: Confirm topology
Inside Mininet:
```bash
pingall
```

### Step 2: Test connectivity
Run:
```bash
h1 ping -c 3 h3
h2 ping -c 3 h4
```

### Step 3: Test throughput
Run:
```bash
h3 iperf -s &
h1 iperf -c 10.0.0.3
```

### Step 4: Check flow tables
In another terminal:
```bash
sudo ovs-ofctl dump-flows s1
sudo ovs-ofctl dump-flows s2
```

### Step 5: Save logs
```bash
sudo ovs-ofctl dump-flows s1 > logs/s1_flows_after_iperf.txt
sudo ovs-ofctl dump-flows s2 > logs/s2_flows_after_iperf.txt
```

## Test Scenarios

### Scenario 1: Normal Forwarding
Expected:
- Ping succeeds between allowed hosts.
- Flow entries are installed in the switch.
- Packet counters increase after traffic.

### Scenario 2: Dynamic Flow Updates
Expected:
- After repeated ping or iperf traffic, packet and byte counters increase.
- Flow table entries show active usage.
- Switch behavior updates dynamically based on traffic.

## Flow Table Observation
The flow table output shows:
- `priority`
- source and destination match fields
- output action
- `idle_timeout`
- `hard_timeout`
- `n_packets`
- `n_bytes`

Rules with nonzero or increasing counters are considered active. Rules that remain unchanged are considered unused.

## Expected Output
You should observe:
- successful Mininet startup,
- controller-switch connection,
- ping success between hosts,
- iperf throughput results,
- flow entries visible in `ovs-ofctl dump-flows`,
- increasing packet and byte counters after traffic.

## Proof of Execution
Include screenshots and logs for:
- Mininet startup,
- ping results,
- iperf results,
- flow table dumps,
- controller logs.

Suggested files:
- `screenshots/ping_success.png`
- `screenshots/iperf_result.png`
- `screenshots/flow_dump_before.png`
- `screenshots/flow_dump_after.png`
- `logs/s1_flows_after_iperf.txt`
- `logs/s2_flows_after_iperf.txt`

## Observations
- The controller installs flow rules after packet-in events.
- The switch forwards repeated traffic using installed entries.
- Packet and byte counters increase when traffic matches the rules.
- This demonstrates controller-switch interaction and dynamic SDN behavior.

## References
- Mininet Walkthrough.
- POX documentation.
- Open vSwitch documentation.
- Course guidelines for the Orange SDN project.

## Notes
This project is designed to be simple, explainable, and demo-friendly. It is suitable for showing flow rule behavior, performance observation, and validation during viva/demo.
