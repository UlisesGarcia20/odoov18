# ⚡ Quick Start - Deploy Odoo 18 on OKD in 5 Minutes

---

## 🚀 Automated Deployment (Recommended)

### Step 1: Prepare

```bash
# Clone repository
git clone https://github.com/UlisesGarcia20/odoov18.git
cd odoov18

# Make script executable
chmod +x deploy-odoo18.sh

# Verify OKD access
oc cluster-info
oc get namespace odoo-crm
```

### Step 2: Deploy

```bash
./deploy-odoo18.sh
```

The script will:
- ✅ Validate prerequisites
- ✅ Create secrets with database credentials
- ✅ Create storage (PVC)
- ✅ Deploy Odoo 18
- ✅ Wait for initialization
- ✅ Display access URL

**Duration**: 2-5 minutes

### Step 3: Access

```
URL: https://odoo18-route-odoo-crm.apps.<your-domain>/web/login
Username: admin
Password: admin
```

---

## 🔧 Manual Deployment (If Preferred)

```bash
# Step 1: Create database credentials secret
oc apply -f manifests/secret-18.yaml

# Step 2: Create storage volume
oc apply -f manifests/pvc-18.yaml

# Step 3: Deploy Odoo
oc apply -f manifests/odoo-18.yaml

# Step 4: Get access URL
oc get route odoo18-route -n odoo-crm -o jsonpath='{.spec.host}'
```

---

## ✅ Verify Deployment

```bash
# Check pod status (should be Running 1/1)
oc get pods -n odoo-crm -l app=odoo18

# View logs in real-time
oc logs deployment/odoo18 -n odoo-crm -f

# Wait for: "HTTP service (werkzeug) running on"
```

---

## 🌐 First Login

1. Open URL: `https://odoo18-route-odoo-crm.apps.<domain>/web/login`
2. Login with: `admin` / `admin`
3. Wait for dashboard to load (may take 30 seconds)

---

## 🔐 Change Password (Important)

1. Click your avatar (top right)
2. Select "Preferences"
3. Enter new password
4. Save

---

## 📦 Install Modules

1. Go to: Menu → Apps
2. Search for desired module (e.g., "CRM")
3. Click "Activate"
4. Wait for installation

---

## ⏱️ Initialization Timeline

| Time | Status |
|------|--------|
| 0-1 min | Pod starting, downloading image |
| 1-2 min | Creating Odoo configuration |
| 2-5 min | Initializing database, loading modules |
| 5+ min | ✅ Ready to use |

---

## ❌ If It Fails

### "Application is not available"
- Wait 2-5 minutes (still initializing)
- Clear browser cache (Ctrl+Shift+Delete)
- Try incognito/private window

### Pod shows CrashLoopBackOff
```bash
# Check previous logs
oc logs deployment/odoo18 -n odoo-crm --previous

# Check if PostgreSQL is available
oc get pods -n odoo-crm -l app=postgresql
```

### "Wrong login/password"
- Use exactly: `admin` / `admin`
- Ensure you're on `/web/login` path
- If still fails, database may not be initialized yet

### Detailed troubleshooting:
See **DEPLOYMENT.md** file

---

## 🎯 Key Information

**Database Details**
```
Host: postgresql
Port: 5432
User: odoo
Password: odoo123456
Database: odoo18
```

**Storage**
```
Size: 10GB
Mount: /bitnami/odoo
Temp data: /tmp/odoo18/
```

**Access URL Format**
```
https://odoo18-route-odoo-crm.apps.operations.imola-solutions.com/web/login
                     ↑                  ↑
                namespace            cluster domain
```

---

## 🔄 Useful Commands

```bash
# View all pods in namespace
oc get pods -n odoo-crm

# View pod details
oc describe pod -l app=odoo18 -n odoo-crm

# Get logs (last 50 lines)
oc logs deployment/odoo18 -n odoo-crm --tail=50

# Connect to pod terminal
oc exec -it deployment/odoo18 -n odoo-crm -- bash

# Restart Odoo
oc delete pod -l app=odoo18 -n odoo-crm

# View resource usage
oc top pod -n odoo-crm -l app=odoo18

# Get route URL
oc get route odoo18-route -n odoo-crm -o jsonpath='{.spec.host}'
```

---

## 📊 What Gets Created

```
✅ Secret: odoo18-db-secret (database credentials)
✅ PVC: odoo18-data-pvc (10GB storage)
✅ Deployment: odoo18 (Odoo application)
✅ Service: odoo18-service (internal access)
✅ Route: odoo18-route (external HTTP/HTTPS access)
```

---

## 🗑️ Cleanup (If Needed)

```bash
# Delete entire Odoo 18 deployment
oc delete deployment odoo18 -n odoo-crm
oc delete svc odoo18-service -n odoo-crm
oc delete route odoo18-route -n odoo-crm
oc delete pvc odoo18-data-pvc -n odoo-crm
oc delete secret odoo18-db-secret -n odoo-crm
```

---

## 🎓 Next Steps

1. ✅ Deploy Odoo (this guide)
2. 🔐 Change admin password
3. 📚 Read DEPLOYMENT.md for details
4. 📦 Install CRM module
5. ⚙️ Configure company info
6. 💾 Setup backup strategy

---

**Duration**: ~10 minutes total
**Difficulty**: ⭐ Very Easy
**Requirements**: OKD cluster + PostgreSQL

---

For detailed documentation, see **[DEPLOYMENT.md](./DEPLOYMENT.md)**
