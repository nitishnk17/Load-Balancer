# Load Balancer with Health Monitoring

[![C++](https://img.shields.io/badge/C++-17-blue.svg)](https://isocpp.org/)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS-lightgrey.svg)](https://github.com/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Building](#building)
- [Configuration](#configuration)
- [Usage](#usage)
  - [Quick Start](#quick-start)
  - [Manual Execution](#manual-execution)
  - [Automated Experiments](#automated-experiments)
- [Load Balancing Algorithms](#load-balancing-algorithms)
- [Health Check System](#health-check-system)
- [Metrics and Logging](#metrics-and-logging)
- [Experiments](#experiments)
- [Troubleshooting](#troubleshooting)
- [Performance Tuning](#performance-tuning)
- [Authors](#authors)

## Overview

A high-performance **Load Balancer** implementation that distributes client requests across 4 backend servers. The system implements two distinct load balancing algorithms (Round Robin and Least Response Time) with comprehensive health monitoring and fault tolerance capabilities.

### Key Highlights

- **Multi-threaded Architecture**: Concurrent request handling with thread-safe operations
- **Dual Algorithm Support**: Round Robin and Least Response Time algorithms
- **Health Monitoring**: Automatic health checks every second with exponential moving average RTT tracking
- **Fault Tolerance**: Automatic failover and rerouting from unhealthy backends
- **Comprehensive Logging**: Detailed metrics for performance analysis

## Architecture

```
┌─────────┐      ┌──────────────┐      ┌──────────┐
│ Clients │─────▶│     Load     │─────▶│ Backend  │
│         │      │   Balancer   │      │ Server 1 │
└─────────┘      │              │      └──────────┘
                 │  Port 8000   │      ┌──────────┐
                 │              │─────▶│ Backend  │
                 │ - Forwards   │      │ Server 2 │
                 │ - Routes     │      └──────────┘
                 │ - Monitors   │      ┌──────────┐
                 │              │─────▶│ Backend  │
                 │ Health       │      │ Server 3 │
                 │ Checks       │      └──────────┘
                 │ (1/sec)      │      ┌──────────┐
                 │              │─────▶│ Backend  │
                 └──────────────┘      │ Server 4 │
                                       └──────────┘
```

## Features

### Load Balancer

- **Concurrent Request Handling**: Multiple client threads supported with thread-safe operations
- **Health Monitoring**: Automatic health checks every 1 second with configurable timeout
- **Dual Algorithm Support**: Round Robin (RR) and Least Response Time (LRT)
- **Comprehensive Logging**: Request metrics, health check data, and RTT tracking
- **Fault Tolerance**: Automatic rerouting from unhealthy backends
- **Configurable**: JSON-based configuration for flexible deployment

### Backend Servers

- **4 Independent Instances**: Running on ports 9001-9004
- **RESTful API**: PUT/GET operations for key-value storage
- **Health Check Endpoint**: Responds to health probes from load balancer
- **FCFS Scheduling**: First-Come-First-Served with 4 worker threads per server
- **Individual Metrics**: Separate logging for each backend instance

## Project Structure

```
.
├── lb.cpp                  # Load balancer main implementation
├── lb_config.h/cpp         # Configuration parser for load balancer
├── lb_algorithm.h/cpp      # LB algorithms (Round Robin & Least Response Time)
├── health_check.h/cpp      # Health monitoring system
├── config_lb.json          # Load balancer configuration file
├── start_backends.sh       # Shell script to start 4 backend servers
├── stop_backends.sh        # Shell script to stop all backends
├── run_lb_experiments.sh   # Automated experiment runner
├── Makefile                # Build system
├── README.md               # This file
│
├── protocol.h/cpp          # Communication protocol (includes health check)
├── server.cpp              # Backend server with health check support
├── client.cpp              # Client application
├── config.cpp/h            # Configuration utilities
├── utils.cpp/h             # Utility functions
└── testdata/               # Test data files
```

## Prerequisites

Before building and running the project, ensure you have:

- **Compiler**: g++ with C++17 support (gcc 7.0 or higher)
- **Threading**: POSIX threads (pthread) library
- **Platform**: Linux or macOS (Unix-like environment)
- **Build Tools**: GNU Make
- **Shell**: Bash (for running automation scripts)

## Building

### Compilation

```bash
# Clean previous builds
make clean

# Build all executables
make all
```

This will generate three executables:
- **`server`** - Backend server application
- **`client`** - Client application for testing
- **`lb`** - Load balancer application

### Verification

After building, you should see:
```bash
$ ls -l server client lb
-rwxr-xr-x  1 user  group  server
-rwxr-xr-x  1 user  group  client
-rwxr-xr-x  1 user  group  lb
```

## Configuration

We've set up two configuration files to make the system flexible and easy to customize.

### Load Balancer Configuration (`config_lb.json`)

This file defines where the load balancer runs and the addresses of all backend servers:

```json
{
    "lb_ip": "127.0.0.1",
    "lb_port": 8000,
    "server1_ip": "127.0.0.1",
    "server1_port": 9001,
    "server2_ip": "127.0.0.1",
    "server2_port": 9002,
    "server3_ip": "127.0.0.1",
    "server3_port": 9003,
    "server4_ip": "127.0.0.1",
    "server4_port": 9004
}
```

### Client Configuration (`config.json`)

This tells clients where to connect (which should be the load balancer address):

```json
{
    "server_ip": "127.0.0.1",
    "server_port": 8000,
    "server_threads": 4,
    "client_threads": 8
}
```

**Important**: Make sure clients point to port 8000 (the load balancer), not directly to backend servers on ports 9001-9004.

## Usage

### Quick Start

The easiest way to run the complete system is using our automated script:

```bash
# Make scripts executable
chmod +x *.sh

# Run all experiments automatically
./run_lb_experiments.sh
```

This script will:
1. Start all 4 backend servers
2. Run experiments with both Round Robin and Least Response Time algorithms
3. Test with varying client loads (4, 8, 16, and 32 clients)
4. Collect health check logs and performance metrics
5. Save all results to the `results_lb/` directory
6. Clean up and stop all servers

### Manual Execution

If you want more control over the process, you can run each component manually:

#### Step 1: Start Backend Servers

```bash
./start_backends.sh
```

This starts 4 independent backend servers on ports 9001-9004. Each server will run with 4 worker threads.

#### Step 2: Start the Load Balancer

Choose which algorithm you want to test:

**Option A - Round Robin:**
```bash
./lb --algo rr
```

**Option B - Least Response Time:**
```bash
./lb --algo lrt
```

The load balancer will start on port 8000 and immediately begin health checking all backend servers.

#### Step 3: Run Client Tests

Make sure your `config.json` points to port 8000 (the load balancer), then:

```bash
# For interactive mode (manual PUT/GET commands)
./client --interactive

# For automated testing with test data
./client --test testdata/ --requests 20
```

#### Step 4: Monitor the System

While everything is running, you can watch the logs in real-time:

```bash
# Watch health checks
tail -f health_check.log

# Watch load balancer metrics
tail -f lb_metrics.log

# Watch individual backend logs
tail -f backend1.log backend2.log backend3.log backend4.log
```

#### Step 5: Stop Everything

When you're done testing:

```bash
# Stop all backend servers
./stop_backends.sh

# Stop load balancer (Ctrl+C or)
pkill lb

# Stop any remaining clients
pkill client
```


## Load Balancing Algorithms

We implemented two different algorithms to compare their performance under various conditions.

### 1. Round Robin (RR)

**The idea**: Distribute requests evenly across all healthy backends in a circular fashion, giving each server a fair turn.

**How it works**:
1. Keep track of which server got the last request (using `current_index`)
2. When a new request comes in, try to send it to the next server in line
3. If that server is healthy, send the request there
4. If not, skip to the next one
5. Move the index forward (wrapping around to 0 after the last server)

**Best for**:
- Servers with similar hardware and capacity
- Predictable, uniform workloads
- Simple setups where you want fair distribution

**Trade-offs**:
- Doesn't consider server performance or current load
- May send requests to slower servers just as often as fast ones
- Simple to implement and understand

### 2. Least Response Time (LRT)

**The idea**: Send each request to the backend that's responding the fastest right now, based on real-time health check data.

**How it works**:
1. Every second, the health check measures how quickly each server responds
2. We calculate a moving average of response times using exponential smoothing (α=0.3)
3. When a request arrives, pick the server with the lowest average response time
4. If multiple servers have the same response time, fall back to Round Robin

**Best for**:
- Servers with different hardware capabilities
- Varying workloads or when some servers might be under more load
- Situations where you want to optimize for performance

**Trade-offs**:
- More complex than Round Robin
- Relies on health check RTT being representative of actual request processing time
- Can lead to "hot spots" where the fastest server gets more traffic


## Health Check System

One of the key features we built is a robust health monitoring system that runs continuously in the background.

### How It Works

The load balancer maintains a separate thread that checks each backend server every second. Here's the simple protocol:

```
Load Balancer → Backend: "HEALTH\n"
Backend → Load Balancer: "HEALTH_OK\n"
```

### Health Check Details

- **Frequency**: Every 1 second per backend
- **Timeout**: 1000ms (1 second) - if a server doesn't respond in time, it's marked as failed
- **Failure Threshold**: After 3 consecutive failed health checks, we mark the server as unhealthy
- **RTT Tracking**: We use exponential moving average (α=0.3) to smooth out response time measurements

### What Happens When a Server Fails?

If a backend fails health checks, the load balancer automatically stops sending traffic to it. Once the server comes back online and starts responding to health checks again, it's automatically added back to the rotation. This makes the system resilient to temporary server failures.

### Health Check Logs

All health check results are logged to `health_check.log` in CSV format:

```csv
timestamp_ms,backend_id,ip,port,rtt_ms,status
1234567890123,1,127.0.0.1,9001,2.45,OK
1234567891123,2,127.0.0.1,9002,-1,FAIL
```

This data is useful for analyzing server reliability and performance over time.

## Metrics and Logging

We implemented comprehensive logging to help analyze system performance.

### Load Balancer Metrics

**File**: `lb_metrics.log`

Every request that passes through the load balancer is logged with:

```csv
timestamp_ms,request_type,backend_selected,response_time_ms
1234567890123,PUT,2,45.67
1234567891234,GET,1,23.45
```

This helps you see which backend handled each request and how long it took.

### Backend Server Logs

Each backend server generates its own logs:
- **Console output**: `backend1.log` through `backend4.log` - general server activity
- **Request metrics**: Individual `metrics.csv` files with detailed per-request timing data

## Experiments

We designed several experiments to test and compare the load balancing algorithms.

### Experiment 1: Algorithm Comparison Under Different Loads

**Goal**: Compare Round Robin vs Least Response Time under various client loads

**Setup**:
- Test with 4, 8, and 16 concurrent clients
- Each client makes 20 requests
- Run both algorithms with the same workload

**What we measure**:
- Request distribution across backends
- Average and P95 response times
- Throughput

### Experiment 2: High Load Stress Test

**Goal**: See how the algorithms perform when the system is pushed hard

**Setup**:
- 32 concurrent clients
- 50 requests per client thread
- Monitor system behavior under stress

**What to watch for**:
- Do the algorithms still make good decisions?
- How does request distribution change?
- Any performance degradation?

### Experiment 3: Fault Tolerance Testing

**Goal**: Verify that the system gracefully handles backend failures

**Setup**:
1. Start with all 4 backends healthy (baseline)
2. Kill one backend during an active test (using `kill` or `pkill`)
3. Observe how quickly the load balancer detects the failure
4. Verify requests are redistributed to healthy backends

**What to verify**:
- No requests fail after detection
- Automatic failover happens within 3 seconds (3 health check cycles)
- When the backend comes back, it's automatically added back

### Running Your Own Experiments

You can modify `run_lb_experiments.sh` to test different scenarios, or run experiments manually with different parameters in `config.json`.

## Troubleshooting

Here are solutions to common problems we encountered during development:

### "Address already in use" or Backends Won't Start

```bash
# Check what's using the ports
netstat -tuln | grep -E "900[1-4]|8000"

# Or on macOS
lsof -i :9001-9004,8000

# Kill any existing processes
./stop_backends.sh
pkill -9 server lb
```

### Load Balancer Can't Connect to Backends

```bash
# First, verify backends are actually running
ps aux | grep server

# Check if they're listening on the right ports
netstat -tuln | grep -E "900[1-4]"

# Look at backend logs for errors
tail -f backend*.log

# Check if health checks are working
tail -f health_check.log
```

### Clients Get "Connection Refused"

```bash
# Make sure the load balancer is running
ps aux | grep lb

# Verify it's listening on port 8000
netstat -tuln | grep 8000

# Double-check your config.json
cat config.json | grep server_port
# Should show 8000, not 9001-9004
```

### One Backend Gets All the Traffic

This might happen if:
- You're using LRT and one server is much faster than others
- The other backends are failing health checks (check `health_check.log`)
- There's a bug (if using RR, distribution should be even)

## Performance Tuning

If you want to experiment with different configurations:

1. **More worker threads per backend**: Edit `start_backends.sh` and increase `server_threads` (default is 4)
2. **Different health check frequency**: Modify `HEALTH_CHECK_INTERVAL` in `health_check.cpp` (default is 1000ms)
3. **RTT smoothing factor**: Adjust `RTT_ALPHA` in `health_check.cpp` (default is 0.3)

After changing any constants, remember to rebuild with `make clean && make all`.

## Cleanup

When you're done and want to clean up everything:

```bash
# Clean compiled binaries
make clean

# Stop all running processes
./stop_backends.sh
pkill lb client server

# Remove all logs and results (be careful!)
rm -f *.log *.pid backend*.log
rm -rf results_lb/
```

## Authors

This project was developed as a pair programming assignment by:

- **Girish Singh Thakur** (2025MCS2973)
- **Nitish Kumar** (2025MCS2100)

We worked together on all aspects of the project, from design and implementation to testing and documentation.

---

**Course**: Advanced Computer Networks
**Assignment**: Part B - Load Balancer Implementation


