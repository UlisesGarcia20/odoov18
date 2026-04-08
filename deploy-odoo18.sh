#!/bin/bash

# ============================================================================
# Odoo 18 Automated Deployment Script for OKD
# ============================================================================
# Usage: ./deploy-odoo18.sh
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="odoo-crm"
APP_NAME="odoo18"

# Helper functions
print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# ============================================================================
# VALIDATION
# ============================================================================
print_header "VALIDATING PREREQUISITES"

# Check oc CLI
if ! command -v oc &> /dev/null; then
    print_error "oc CLI not found"
    echo "Download from: https://mirror.openshift.com/pub/openshift-v4/clients/ocp/"
    exit 1
fi
print_success "oc CLI installed"

# Check OKD connection
if ! oc cluster-info &> /dev/null; then
    print_error "Not connected to OKD cluster"
    echo "Run: oc login <cluster-url>"
    exit 1
fi
print_success "Connected to OKD cluster"

# Check namespace
if ! oc get namespace $NAMESPACE &> /dev/null; then
    print_warning "Namespace $NAMESPACE does not exist, creating..."
    oc create namespace $NAMESPACE
    print_success "Namespace created"
else
    print_success "Namespace $NAMESPACE exists"
fi

# Check PostgreSQL
if ! oc get pod -n $NAMESPACE -l app=postgresql &> /dev/null; then
    print_error "PostgreSQL not found in namespace $NAMESPACE"
    echo "Please deploy PostgreSQL first"
    exit 1
fi
print_success "PostgreSQL available"

# ============================================================================
# DEPLOYMENT
# ============================================================================
print_header "DEPLOYING ODOO 18"

# Create Secret
echo "Creating Secret..."
oc apply -f manifests/secret-18.yaml
print_success "Secret created"

# Create PVC
echo "Creating PersistentVolumeClaim..."
oc apply -f manifests/pvc-18.yaml
print_success "PVC created"

# Wait for PVC to be bound
echo "Waiting for PVC to be bound..."
for i in {1..30}; do
    if oc get pvc odoo18-data-pvc -n $NAMESPACE -o jsonpath='{.status.phase}' | grep -q "Bound"; then
        print_success "PVC bound successfully"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "PVC not bound after 30 seconds"
        exit 1
    fi
    sleep 1
done

# Deploy Odoo
echo "Deploying Odoo 18..."
oc apply -f manifests/odoo-18.yaml
print_success "Deployment created"

# ============================================================================
# INITIALIZATION
# ============================================================================
print_header "WAITING FOR ODOO INITIALIZATION"

echo "Waiting for pod to start (1-2 minutes)..."
for i in {1..60}; do
    POD_STATUS=$(oc get pod -n $NAMESPACE -l app=odoo18 -o jsonpath='{.items[0].status.phase}' 2>/dev/null)
    if [ "$POD_STATUS" = "Running" ]; then
        print_success "Pod is running"
        break
    fi
    if [ $i -eq 60 ]; then
        print_error "Pod did not start after 60 seconds"
        exit 1
    fi
    echo -n "."
    sleep 1
done

echo ""
echo "Waiting for Odoo to initialize (2-5 minutes)..."
MAX_WAIT=300
START_TIME=$(date +%s)

while true; do
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))

    if [ $ELAPSED -gt $MAX_WAIT ]; then
        print_warning "Initialization timeout - Odoo may still be loading"
        break
    fi

    if oc logs deployment/odoo18 -n $NAMESPACE 2>/dev/null | grep -q "HTTP service (werkzeug) running on"; then
        print_success "Odoo initialized successfully"
        break
    fi

    sleep 2
done

# ============================================================================
# SUCCESS INFO
# ============================================================================
print_header "DEPLOYMENT COMPLETED ✓"

# Get Route info
ROUTE_HOST=$(oc get route odoo18-route -n $NAMESPACE -o jsonpath='{.spec.host}' 2>/dev/null || echo "")

if [ -n "$ROUTE_HOST" ]; then
    echo -e "${GREEN}Odoo 18 is available at:${NC}"
    echo ""
    echo -e "  ${BLUE}https://$ROUTE_HOST/web/login${NC}"
    echo ""
    echo -e "${GREEN}Default Credentials:${NC}"
    echo "  Username: admin"
    echo "  Password: admin"
    echo ""
    echo -e "${YELLOW}IMPORTANT:${NC}"
    echo "  • Change admin password after first login"
    echo "  • If 'Application not available':"
    echo "    - Wait 2-5 minutes more"
    echo "    - Clear browser cache (Ctrl+Shift+Delete)"
    echo "    - Try incognito/private window"
    echo ""
    echo -e "${GREEN}Useful Commands:${NC}"
    echo "  • Pod status: oc get pods -n odoo-crm -l app=odoo18"
    echo "  • View logs: oc logs deployment/odoo18 -n odoo-crm -f"
    echo "  • Connect: oc exec -it deployment/odoo18 -n odoo-crm -- bash"
    echo "  • Restart: oc delete pod -l app=odoo18 -n odoo-crm"
    echo ""
else
    print_warning "Could not retrieve Route URL"
    echo "Get it manually with:"
    echo "  oc get route odoo18-route -n $NAMESPACE -o jsonpath='{.spec.host}'"
fi

print_success "Deployment complete!"
