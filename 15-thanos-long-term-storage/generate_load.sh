#!/bin/bash
echo "Generating load for metrics collection..."
for i in {1..100}; do
dd if=/dev/zero of=/dev/null bs=1M count=100 2>/dev/null &
sleep 1
kill $! 2>/dev/null || true

echo "Test data $i" > /tmp/test_file_$i
rm -f /tmp/test_file_$i

echo "Generated load iteration $i"
sleep 2
done
echo "Load generation complete"
