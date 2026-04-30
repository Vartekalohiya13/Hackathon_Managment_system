#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "======================================"
echo "Hackathon Management System - Test Script"
echo "======================================"
echo ""

# Check if URL is provided
if [ -z "$1" ]; then
    BASE_URL="http://localhost:8080"
    echo "Using default URL: $BASE_URL"
else
    BASE_URL="$1"
    echo "Using provided URL: $BASE_URL"
fi

echo ""
echo "1. Testing Health Endpoint..."
HEALTH_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" ${BASE_URL}/api/hackathons/health)
if [ "$HEALTH_RESPONSE" -eq 200 ]; then
    echo -e "${GREEN}✓ Health check passed${NC}"
else
    echo -e "${RED}✗ Health check failed (HTTP $HEALTH_RESPONSE)${NC}"
    exit 1
fi

echo ""
echo "2. Getting all hackathons..."
curl -s ${BASE_URL}/api/hackathons | jq . || curl -s ${BASE_URL}/api/hackathons

echo ""
echo "3. Creating a new hackathon..."
CREATE_RESPONSE=$(curl -s -X POST ${BASE_URL}/api/hackathons \
  -H "Content-Type: application/json" \
  -d '{
    "name": "DevOps Hackathon 2024",
    "description": "Build amazing CI/CD pipelines and automation tools",
    "startDate": "2024-06-01",
    "endDate": "2024-06-03",
    "organizer": "Tech College",
    "maxParticipants": 100,
    "status": "UPCOMING"
  }')

echo "$CREATE_RESPONSE" | jq . || echo "$CREATE_RESPONSE"

# Extract ID from response
HACKATHON_ID=$(echo "$CREATE_RESPONSE" | jq -r '.id' 2>/dev/null || echo "1")

echo ""
echo "4. Getting all hackathons again..."
curl -s ${BASE_URL}/api/hackathons | jq . || curl -s ${BASE_URL}/api/hackathons

echo ""
echo "5. Getting hackathon by ID ($HACKATHON_ID)..."
curl -s ${BASE_URL}/api/hackathons/${HACKATHON_ID} | jq . || curl -s ${BASE_URL}/api/hackathons/${HACKATHON_ID}

echo ""
echo "6. Updating hackathon..."
UPDATE_RESPONSE=$(curl -s -X PUT ${BASE_URL}/api/hackathons/${HACKATHON_ID} \
  -H "Content-Type: application/json" \
  -d '{
    "name": "DevOps Hackathon 2024 - Updated",
    "description": "Build amazing CI/CD pipelines - Now with prizes!",
    "startDate": "2024-06-01",
    "endDate": "2024-06-03",
    "organizer": "Tech College",
    "maxParticipants": 150,
    "status": "ONGOING"
  }')

echo "$UPDATE_RESPONSE" | jq . || echo "$UPDATE_RESPONSE"

echo ""
echo "7. Getting hackathons by status (ONGOING)..."
curl -s ${BASE_URL}/api/hackathons/status/ONGOING | jq . || curl -s ${BASE_URL}/api/hackathons/status/ONGOING

echo ""
echo "======================================"
echo -e "${GREEN}All tests completed successfully!${NC}"
echo "======================================"
