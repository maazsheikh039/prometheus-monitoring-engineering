#!/bin/bash

echo "Generating system load for monitoring test..."

# CPU load
echo "Starting CPU load..."
for i in {1..4}; do
yes > /dev/null &
done

# Memory load
echo "Starting memory load..."
stress-ng --vm 1 --vm-bytes 512M --timeout 60s &

# Disk I/O load
echo "Starting disk I/O load..."
dd if=/dev/zero of=/tmp/testfile bs=1M count=100 &

echo "Load generation started. Monitor for 60 seconds..."
echo "Use Ctrl+C to stop early or wait for automatic cleanup."

sleep 60

# Cleanup
echo "Cleaning up..."
killall yes 2>/dev/null
killall stress-ng 2>/dev/null
rm -f /tmp/testfile

echo "Load generation completed."
