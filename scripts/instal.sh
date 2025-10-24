#!/bin/bash

# Installation script for process monitoring
set -e

SCRIPT_NAME="monitoring.sh"
SERVICE_NAME="monitoring.service"
TIMER_NAME="monitoring.timer"
INSTALL_DIR="/usr/local/bin"
SYSTEMD_DIR="/etc/systemd/system"
LOG_FILE="/var/log/monitoring.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root"
        exit 1
    fi
}

# Install main script
install_script() {
    print_status "Installing monitoring script..."
    
    if [ ! -f "$SCRIPT_NAME" ]; then
        print_error "Script $SCRIPT_NAME not found in current directory"
        exit 1
    fi
    
    cp "$SCRIPT_NAME" "$INSTALL_DIR/"
    chmod +x "$INSTALL_DIR/$SCRIPT_NAME"
    print_status "Script installed to $INSTALL_DIR/$SCRIPT_NAME"
}

# Install systemd service
install_service() {
    print_status "Installing systemd service..."
    
    if [ ! -f "$SERVICE_NAME" ]; then
        print_error "Service file $SERVICE_NAME not found"
        exit 1
    fi
    
    cp "$SERVICE_NAME" "$SYSTEMD_DIR/"
    print_status "Service installed to $SYSTEMD_DIR/$SERVICE_NAME"
}

# Install systemd timer
install_timer() {
    print_status "Installing systemd timer..."
    
    if [ ! -f "$TIMER_NAME" ]; then
        print_error "Timer file $TIMER_NAME not found"
        exit 1
    fi
    
    cp "$TIMER_NAME" "$SYSTEMD_DIR/"
    print_status "Timer installed to $SYSTEMD_DIR/$TIMER_NAME"
}

# Create log file
setup_logging() {
    print_status "Setting up logging..."
    
    touch "$LOG_FILE"
    chmod 644 "$LOG_FILE"
    print_status "Log file created: $LOG_FILE"
}

# Enable and start services
enable_services() {
    print_status "Enabling and starting services..."
    
    systemctl daemon-reload
    systemctl enable "$TIMER_NAME"
    systemctl start "$TIMER_NAME"
    
    print_status "Timer enabled and started"
}

# Verify installation
verify_installation() {
    print_status "Verifying installation..."
    
    # Check if script is executable
    if [ ! -x "$INSTALL_DIR/$SCRIPT_NAME" ]; then
        print_error "Script is not executable"
        exit 1
    fi
    
    # Check if systemd units are loaded
    if ! systemctl is-enabled "$TIMER_NAME" > /dev/null 2>&1; then
        print_error "Timer is not enabled"
        exit 1
    fi
    
    # Check if timer is active
    if ! systemctl is-active "$TIMER_NAME" > /dev/null 2>&1; then
        print_error "Timer is not active"
        exit 1
    fi
    
    print_status "Installation verified successfully"
}

# Main installation function
main() {
    print_status "Starting installation of process monitoring system..."
    
    check_root
    install_script
    install_service
    install_timer
    setup_logging
    enable_services
    verify_installation
    
    print_status "Installation completed successfully!"
    echo ""
    print_status "Useful commands:"
    echo "  sudo systemctl status $TIMER_NAME"
    echo "  sudo journalctl -u $SERVICE_NAME -f"
    echo "  sudo tail -f $LOG_FILE"
}

# Run main function
main "$@"