# Process Monitoring System

A bash-based monitoring solution for Linux processes with systemd integration.

## Features

- Monitors process status every minute
- Detects process restarts
- Sends HTTPS requests to monitoring server
- Comprehensive logging
- Systemd service and timer integration

## Requirements

- Linux with systemd
- curl
- bash 4.0+

## Installation

### Quick Install

```bash
git clone https://github.com/NiceTulipe/test_bash.git
cd test_bash
sudo scripts/install.sh