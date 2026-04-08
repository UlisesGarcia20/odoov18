# Odoo 18 Complete Deployment Guide for OKD

**Comprehensive step-by-step guide for deploying Odoo 18 on OpenShift Kubernetes Distribution**

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Architecture Overview](#architecture-overview)
3. [Deployment Methods](#deployment-methods)
4. [Detailed Configuration](#detailed-configuration)
5. [Verification](#verification)
6. [Troubleshooting](#troubleshooting)
7. [Post-Deployment](#post-deployment)

---

## Prerequisites

### 1. OKD/OpenShift Cluster Access

```bash
# Verify cluster access
oc cluster-info

# Expected output:
# Kubernetes master is running at https://...
# To further debug and diagnose cluster problems, use 'kubectl cluster-info dump'
```

### 2. oc CLI Tool

```bash
# Check version
oc version

# Expected output:
# Client Version: 4.10+
# Server Version: 4.10+
```

If not installed, download from: https://mirror.openshift.com/pub/openshift-v4/clients/ocp/

### 3. Namespace

```bash
# Check if namespace exists
oc get namespace odoo-crm

# If not, create it
oc create namespace odoo-crm
```

### 4. PostgreSQL Availability

```bash
# Verify PostgreSQL is running
oc get pod -n odoo-crm -l app=postgresql

# Expected output:
# NAME            READY   STATUS    RESTARTS   AGE
# postgresql-0    1/1     Running   0          XXh
```

---

## Architecture Overview

### Components

```
┌─────────────────────────────────────────────┐
│ OKD Cluster: odoo-crm Namespace             │
├─────────────────────────────────────────────┤
│                                              │
│  ┌─────────────────────────────────────┐   │
│  │ Route: odoo18-route                 │   │
│  │ ├─ Hostname: odoo18-route-odoo-crm. │   │
│  │ │  apps.<domain>                    │   │
│  │ └─ Port: 8069 (HTTP)                │   │
│  └─────────────────────────────────────┘   │
│           ↓                                  │
│  ┌─────────────────────────────────────┐   │
│  │ Service: odoo18-service             │   │
│  │ └─ ClusterIP: 172.30.x.x:8069      │   │
│  └─────────────────────────────────────┘   │
│           ↓                                  │
│  ┌─────────────────────────────────────┐   │
│  │ Deployment: odoo18                  │   │
│  │ └─ Pod: odoo18-XXXXX                │   │
│  │    ├─ Container: odoo18             │   │
│  │    │  ├─ Image: odoo:18             │   │
│  │    │  ├─ Port: 8069                 │   │
│  │    │  └─ Mounts:                    │   │
│  │    │     ├─ /bitnami/odoo (PVC)    │   │
│  │    │     └─ /tmp/odoo18 (emptyDir) │   │
│  │    └─ InitContainer: init-config   │   │
│  │       └─ Creates odoo.conf          │   │
│  └─────────────────────────────────────┘   │
│           ↓                                  │
│  ┌─────────────────────────────────────┐   │
│  │ PostgreSQL (shared service)         │   │
│  │ ├─ Host: postgresql                │   │
│  │ ├─ Port: 5432                      │   │
│  │ ├─ Database: odoo18                │   │
│  │ └─ User: odoo                      │   │
│  └─────────────────────────────────────┘   │
│                                              │
│  Storage:                                    │
│  ├─ PVC: odoo18-data-pvc (10GB)           │
│  └─ emptyDir: sessions, temp data          │
│                                              │
└─────────────────────────────────────────────┘
```

---

## Deployment Methods

### Method 1: Automated Script (Recommended)

#### Step 1: Clone Repository

```bash
git clone https://github.com/UlisesGarcia20/odoov18.git
cd odoov18
```

#### Step 2: Run Script

```bash
chmod +x deploy-odoo18.sh
./deploy-odoo18.sh
```

**What the script does:**
1. ✅ Validates OKD connection
2. ✅ Checks namespace exists
3. ✅ Verifies PostgreSQL availability
4. ✅ Creates Secret with credentials
5. ✅ Creates PersistentVolumeClaim
6. ✅ Deploys Odoo (Deployment + Service + Route)
7. ✅ Waits for initialization
8. ✅ Provides access URL

**Duration:** ~5-10 minutes

### Method 2: Manual Deployment

#### Step 1: Create Secret

```bash
oc apply -f manifests/secret-18.yaml
```

**What it contains:**
- `POSTGRES_USER`: odoo
- `POSTGRES_PASSWORD`: odoo123456

**Verify:**
```bash
oc get secrets -n odoo-crm
# Should show: odoo18-db-secret
```

#### Step 2: Create PersistentVolumeClaim

```bash
oc apply -f manifests/pvc-18.yaml
```

**Specifications:**
- Name: `odoo18-data-pvc`
- Size: 10GB
- Access Mode: ReadWriteOnce

**Verify:**
```bash
oc get pvc -n odoo-crm
# Should show: odoo18-data-pvc STATUS=Bound

# Wait until STATUS is "Bound" before proceeding
```

#### Step 3: Deploy Odoo

```bash
oc apply -f manifests/odoo-18.yaml
```

This creates:
- Deployment: `odoo18`
- Service: `odoo18-service`
- Route: `odoo18-route`

**Verify:**
```bash
# Check Deployment
oc get deployment -n odoo-crm
# Should show: odoo18 with 1 replica

# Check Service
oc get svc -n odoo-crm
# Should show: odoo18-service

# Check Route
oc get route -n odoo-crm
# Should show: odoo18-route with host
```

---

## Detailed Configuration

### Secret: Database Credentials

**File:** `manifests/secret-18.yaml`

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: odoo18-db-secret
  namespace: odoo-crm
type: Opaque
stringData:
  POSTGRES_USER: odoo
  POSTGRES_PASSWORD: odoo123456
```

**Usage:**
- Referenced by Deployment in `initContainer`
- Creates `/etc/odoo/odoo.conf` with connection info
- Database connection: `odoo:odoo123456@postgresql:5432/odoo18`

**Modify if:**
- Your PostgreSQL user is different
- You need a different password
- Your PostgreSQL host is not `postgresql`

### PersistentVolumeClaim: Storage

**File:** `manifests/pvc-18.yaml`

```yaml
spec:
  accessModes:
    - ReadWriteOnce  # Only one pod can write at a time
  resources:
    requests:
      storage: 10Gi  # 10 gigabytes
```

**Storage Usage:**
- Binary Odoo files: ~500MB
- Database schema: ~100MB
- Attachments/uploads: ~100MB
- Available space: ~9GB

**Increase size if needed:**
```bash
# Edit the PVC
oc patch pvc odoo18-data-pvc -n odoo-crm -p \
  '{"spec":{"resources":{"requests":{"storage":"20Gi"}}}}'
```

### Deployment: Application

**File:** `manifests/odoo-18.yaml`

#### InitContainer Configuration

```yaml
initContainers:
- name: init-config
  image: busybox:1.35
  command:
  - sh
  - -c
  - |
    mkdir -p /etc/odoo
    mkdir -p /tmp/odoo18/sessions
    cat > /etc/odoo/odoo.conf << 'EOF'
    [options]
    db_host = postgresql
    db_port = 5432
    db_user = odoo
    db_password = odoo123456
    db_name = odoo18
    addons_path = /usr/lib/python3/dist-packages/odoo/addons
    session_dir = /tmp/odoo18/sessions
    data_dir = /tmp/odoo18/data
    EOF
    mkdir -p /tmp/odoo18/data
```

**Purpose:**
- Runs before main container
- Creates configuration file
- Sets up necessary directories
- Solves OKD permission restrictions

**Why `/tmp` instead of `/var/lib/odoo`:**
- OKD has restrictive security policies
- `/tmp` is writable without special permissions
- Temporary data (sessions) don't need to persist

#### Main Container Configuration

```yaml
containers:
- name: odoo18
  image: odoo:18
  imagePullPolicy: IfNotPresent
  args:
  - "-c"
  - "/etc/odoo/odoo.conf"
  - "-i"
  - "base"
```

**Image:**
- `odoo:18` - Official Odoo image, version 18
- `IfNotPresent` - Don't re-download if already cached

**Args:**
- `-c /etc/odoo/odoo.conf` - Use created config file
- `-i base` - Install base module (initializes database)

#### Volume Mounts

```yaml
volumeMounts:
- name: odoo18-data
  mountPath: /bitnami/odoo        # Persistent data
- name: odoo18-config-vol
  mountPath: /etc/odoo             # Config file
- name: tmp-vol
  mountPath: /tmp/odoo18           # Sessions/temp
```

#### Resource Limits

```yaml
resources:
  requests:
    memory: "512Mi"    # Minimum needed
    cpu: "500m"        # 0.5 CPU cores
  limits:
    memory: "1Gi"      # Maximum allowed
    cpu: "1000m"       # 1 CPU core
```

**Adjust if:**
- Running multiple Odoo instances
- Heavy workload expected
- Limited cluster resources

**Increase for better performance:**
```bash
oc set resources deployment odoo18 \
  --limits=cpu=2,memory=2Gi \
  --requests=cpu=1,memory=1Gi \
  -n odoo-crm
```

#### Volumes

```yaml
volumes:
- name: odoo18-data
  persistentVolumeClaim:
    claimName: odoo18-data-pvc    # Survives pod restart
- name: odoo18-config-vol
  emptyDir: {}                     # Fresh each pod start
- name: tmp-vol
  emptyDir: {}                     # Lost on pod restart
```

### Service: Internal Access

```yaml
apiVersion: v1
kind: Service
metadata:
  name: odoo18-service
spec:
  type: ClusterIP
  ports:
  - port: 8069
    targetPort: 8069
  selector:
    app: odoo18
```

- `ClusterIP` - Internal only, not accessible from outside
- Port mapping: `8069` → pod port `8069`
- Connects to pods with label `app=odoo18`

### Route: External Access

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: odoo18-route
spec:
  to:
    kind: Service
    name: odoo18-service
  port:
    targetPort: 8069
```

- **OpenShift specific** (not in standard Kubernetes)
- Exposes service on HTTP/HTTPS
- Auto-generates hostname: `<route-name>-<namespace>.apps.<domain>`

**Get the generated URL:**
```bash
oc get route odoo18-route -n odoo-crm -o jsonpath='{.spec.host}'
```

---

## Verification

### 1. Check Pod Status

```bash
# Get pod details
oc get pod -n odoo-crm -l app=odoo18

# Expected output:
# NAME                      READY   STATUS    RESTARTS   AGE
# odoo18-XXXXX-XXXXX       1/1     Running   0          2m
```

**READY column:**
- `1/1` = Pod is ready
- `0/1` = Still initializing or has an error

**STATUS column:**
- `Running` = Container is running
- `CrashLoopBackOff` = Container keeps crashing
- `Pending` = Waiting to be scheduled

### 2. View Initialization Logs

```bash
# Live logs
oc logs deployment/odoo18 -n odoo-crm -f

# Last 50 lines
oc logs deployment/odoo18 -n odoo-crm --tail=50

# Previous logs (if pod restarted)
oc logs deployment/odoo18 -n odoo-crm --previous
```

**Success indicators:**
```
INFO ? odoo: Odoo version 18.0-...
INFO ? odoo.service.server: HTTP service (werkzeug) running on odoo18-XXXXX:8069
INFO odoo18 odoo.modules.loading: 12 modules loaded in X.XXs
INFO odoo18 odoo.modules.registry: Registry loaded
```

### 3. Check Service & Route

```bash
# Service endpoints
oc get endpoints odoo18-service -n odoo-crm
# Should show: 10.131.x.x:8069

# Route information
oc describe route odoo18-route -n odoo-crm
# Should show: Host, TLS info, Service

# Get access URL
oc get route odoo18-route -n odoo-crm -o jsonpath='{.spec.host}'
```

### 4. Test HTTP Access

```bash
# Get pod IP
POD_IP=$(oc get pod -n odoo-crm -l app=odoo18 -o jsonpath='{.items[0].status.podIP}')

# Test from within cluster
oc exec -it deployment/odoo18 -n odoo-crm -- curl http://localhost:8069/

# Expected: Redirect to /web/login
```

---

## Troubleshooting

### Problem 1: "Application is not available"

**Symptoms:**
- Error page when accessing Route URL
- Status code: 503 Service Unavailable

**Causes and Solutions:**

**A) Pod still initializing**
```bash
# Check status
oc get pods -n odoo-crm -l app=odoo18

# View logs
oc logs deployment/odoo18 -n odoo-crm -f

# Solution: Wait 2-5 minutes for completion
```

**B) Browser cache**
```bash
# Solution 1: Clear cache
# Ctrl+Shift+Delete → Clear all

# Solution 2: Incognito window
# Ctrl+Shift+N (new incognito window)

# Solution 3: Try different URL
# https://odoo18-route-odoo-crm.apps.<domain>/web/login
```

**C) Route configuration issue**
```bash
# Check service has endpoints
oc get endpoints odoo18-service -n odoo-crm
# Should show: <IP>:8069

# Restart pod
oc delete pod -l app=odoo18 -n odoo-crm
```

### Problem 2: Pod in "CrashLoopBackOff"

**Symptoms:**
- Pod status: CrashLoopBackOff
- Restarts counter keeps increasing
- Pod never reaches Running state

**Solutions:**

```bash
# View error logs
oc logs deployment/odoo18 -n odoo-crm --previous

# Common errors and fixes:

# Error: "Database connection failure"
# Fix: Ensure PostgreSQL is running
oc get pods -n odoo-crm -l app=postgresql

# Error: "PermissionError: [Errno 13]"
# Fix: Check odoo.conf has correct paths
# Should use /tmp, not /var/lib/odoo

# Error: "Address already in use"
# Fix: Port 8069 is already used
# Change port in odoo.conf or manifest
```

### Problem 3: "Wrong login/password"

**Symptoms:**
- Credentials admin/admin don't work
- Error message on login page

**Solutions:**

```bash
# Solution 1: Ensure database is initialized
# Check logs for "modules loaded"
oc logs deployment/odoo18 -n odoo-crm | grep "modules loaded"

# Solution 2: Wait longer for initialization
# Database initialization takes 2-5 minutes
# User admin is created automatically

# Solution 3: Reset admin password
# Connect to PostgreSQL
oc exec postgresql-0 -n odoo-crm -- \
  env PGPASSWORD=odoo123456 \
  psql -h localhost -U odoo -d odoo18 \
  -c "UPDATE res_users SET password='admin' WHERE login='admin';"
```

### Problem 4: PVC Status "Pending"

**Symptoms:**
- `oc get pvc` shows STATUS=Pending
- Pod can't start because PVC not ready

**Solutions:**

```bash
# Check storage classes
oc get storageclass

# Check if there are available persistent volumes
oc get pv

# If no PV available:
# 1. Ask cluster administrator for storage
# 2. Use dynamic provisioning (if supported)
# 3. Increase PV quota

# Check PVC events
oc describe pvc odoo18-data-pvc -n odoo-crm
# Look for warning messages
```

### Problem 5: Port/Connectivity Issues

**Symptoms:**
- Connection refused
- Timeout errors

**Solutions:**

```bash
# Check service selectors match pod labels
oc get pods -n odoo-crm --show-labels | grep odoo18
# Should show: app=odoo18

# Check service definition
oc get svc odoo18-service -n odoo-crm -o yaml
# Verify: selector.app: odoo18, port: 8069

# Check network policies
oc get networkpolicies -n odoo-crm

# Test from within pod
oc exec -it deployment/odoo18 -n odoo-crm -- \
  curl http://localhost:8069/web/login
```

---

## Post-Deployment

### 1. Change Admin Password

1. Access Odoo: `https://<route-url>/web/login`
2. Login with: `admin` / `admin`
3. Click avatar → "Preferences"
4. Set new password
5. Save

### 2. Install Additional Modules

```
Menu → Apps
Search for desired module (e.g., "CRM")
Click "Activate"
Wait for installation
```

### 3. Configure Company

```
Settings → Users & Companies → Companies
Edit your company information
```

### 4. Setup Backup

```bash
# Daily backup script
cat > backup-odoo18.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/backups/odoo18"
mkdir -p $BACKUP_DIR
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)

oc exec postgresql-0 -n odoo-crm -- \
  env PGPASSWORD=odoo123456 \
  pg_dump -h localhost -U odoo -d odoo18 > \
  $BACKUP_DIR/odoo18-$TIMESTAMP.sql

echo "Backup completed: $BACKUP_DIR/odoo18-$TIMESTAMP.sql"
EOF

chmod +x backup-odoo18.sh
```

### 5. Monitor Performance

```bash
# View resource usage
oc top pod -n odoo-crm -l app=odoo18

# If CPU/Memory exceeds limits, increase them
oc set resources deployment odoo18 \
  --limits=memory=2Gi,cpu=2 \
  -n odoo-crm
```

### 6. Scale for Multiple Users

```bash
# Create 3 replicas
oc scale deployment/odoo18 --replicas=3 -n odoo-crm

# Or setup autoscaling
oc autoscale deployment/odoo18 \
  --min=1 --max=5 \
  --cpu-percent=70 \
  -n odoo-crm
```

---

## Support & Resources

**Documentation:**
- [Odoo 18 Documentation](https://www.odoo.com/documentation/18.0/)
- [OpenShift Docs](https://docs.openshift.com/)
- [Kubernetes Docs](https://kubernetes.io/docs/)

**This Repository:**
- [README.md](./README.md) - Overview
- [QUICKSTART.md](./QUICKSTART.md) - Fast deployment
- [DEPLOYMENT.md](./DEPLOYMENT.md) - This file

---

**Last Updated**: 2026-04-08
**Status**: ✅ Production Ready
**Tested On**: OKD 4.14
