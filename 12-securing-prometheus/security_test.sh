#!/bin/bash

echo "=== Prometheus Security Verification ==="
echo

# Test 1: HTTPS Configuration
echo "1. Testing HTTPS Configuration..."
if curl -k -s https://localhost:9090/metrics > /dev/null; then
echo "   ✓ HTTPS is working on port 9090"
else
echo "   ✗ HTTPS failed on port 9090"
fi

# Test 2: Authentication Required
echo "2. Testing Authentication Requirements..."
STATUS_UNAUTH=$(curl -k -s -o /dev/null -w "%{http_code}" https://localhost/)
if [ "$STATUS_UNAUTH" = "401" ] || curl -k -s https://localhost/ | grep -q "401\|Authentication"; then
echo "   ✓ Authentication is required"
else
echo "   ✗ Authentication not enforced"
fi

# Test 3: Admin Access
echo "3. Testing Admin Access..."
if curl -k -s -u admin:CHANGE_ME_ADMIN https://localhost/api/v1/status/config | grep -q "global"; then
echo "   ✓ Admin can access configuration"
else
echo "   ✗ Admin access failed"
fi

# Test 4: Viewer Access
echo "4. Testing Viewer Access..."
if curl -k -s -u viewer:CHANGE_ME_VIEWER "https://localhost/api/v1/query?query=up" | grep -q "success"; then
echo "   ✓ Viewer can query metrics"
else
echo "   ✗ Viewer access failed"
fi

# Test 5: HTTP to HTTPS Redirect
echo "5. Testing HTTP to HTTPS Redirect..."
if curl -s -I http://localhost/ | grep -q "301\|302"; then
echo "   ✓ HTTP redirects to HTTPS"
else
echo "   ✗ HTTP redirect not working"
fi

# Test 6: SSL Certificate
echo "6. Testing SSL Certificate..."
if openssl s_client -connect localhost:443 -servername localhost < /dev/null 2>/dev/null | grep -q "Verify return code: 18"; then
echo "   ✓ SSL certificate is present (self-signed)"
else
echo "   ✗ SSL certificate verification failed"
fi

echo
echo "=== Security Test Complete ==="
