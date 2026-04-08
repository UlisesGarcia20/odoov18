# Odoo 18 - OpenShift Kubernetes Distribution (OKD) Deployment

**Deploy Odoo 18 Community Edition on OKD in 5 minutes**

![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)
![Version](https://img.shields.io/badge/Odoo-18.0-blue)
![License](https://img.shields.io/badge/License-LGPL--3.0-green)

---

## 🚀 Quick Start

```bash
# 1. Clone this repo
git clone https://github.com/UlisesGarcia20/odoov18.git
cd odoov18

# 2. Run deployment script
chmod +x deploy-odoo18.sh
./deploy-odoo18.sh

# 3. Access Odoo
# URL will be provided by the script
# Default credentials: admin / admin
```

**Time: 5-10 minutes**

---

## 📋 What's Included

- ✅ Fully automated deployment script
- ✅ Kubernetes manifests (Secret, PVC, Deployment, Service, Route)
- ✅ PostgreSQL integration
- ✅ Complete documentation
- ✅ Troubleshooting guide

---

## 📖 Documentation

- **[QUICKSTART.md](./QUICKSTART.md)** - Fast deployment guide (5 min read)
- **[DEPLOYMENT.md](./DEPLOYMENT.md)** - Complete step-by-step guide (30 min read)

---

## 🏗️ Architecture

```
OKD Cluster (odoo-crm namespace)
├── Odoo 18 Pod (odoo18 deployment)
├── PostgreSQL Service (postgresql)
├── Service (odoo18-service)
└── Route (odoo18-route) → https://odoo18-route-odoo-crm.apps...
```

---

## 📦 Files

```
odoov18/
├── README.md                    # This file
├── QUICKSTART.md               # Quick deployment guide
├── DEPLOYMENT.md               # Complete documentation
├── CHANGELOG.md                # Version history
├── .gitignore                  # Git ignore rules
├── deploy-odoo18.sh            # Automated deployment script
├── manifests/
│   ├── secret-18.yaml         # Database credentials
│   ├── pvc-18.yaml            # Storage claim
│   └── odoo-18.yaml           # Deployment manifest
└── examples/
    └── odoo.conf.example      # Odoo configuration template
```

---

## ✅ Prerequisites

- **OKD/OpenShift cluster** (v4.10+)
- **oc CLI** installed
- **Logged in** to your OKD cluster
- **Namespace** `odoo-crm` (or create a new one)
- **PostgreSQL** running in the cluster

```bash
# Verify access
oc version
oc cluster-info
oc get namespace odoo-crm
```

---

## 🚀 Deployment Methods

### Method 1: Automated Script (Recommended)

```bash
chmod +x deploy-odoo18.sh
./deploy-odoo18.sh
```

- Validates prerequisites
- Creates all Kubernetes resources
- Waits for initialization
- Provides access URL

### Method 2: Manual Deployment

```bash
# Create Secret
oc apply -f manifests/secret-18.yaml

# Create Storage
oc apply -f manifests/pvc-18.yaml

# Deploy Odoo
oc apply -f manifests/odoo-18.yaml

# Get access URL
oc get route odoo18-route -n odoo-crm -o jsonpath='{.spec.host}'
```

---

## 🌐 Access Odoo

After deployment:

```
URL: https://<provided-by-script>/web/login
Username: admin
Password: admin
```

⚠️ **Important**: Change admin password after first login

---

## 🔧 Configuration

### Default Database
- **Host**: postgresql
- **Port**: 5432
- **User**: odoo
- **Password**: odoo123456
- **Database**: odoo18

### Storage
- **Size**: 10GB
- **Mountpoint**: /bitnami/odoo
- **Data directory**: /tmp/odoo18/data
- **Sessions**: /tmp/odoo18/sessions

### Resource Limits
- **CPU Request**: 500m
- **Memory Request**: 512Mi
- **CPU Limit**: 1000m
- **Memory Limit**: 1Gi

---

## 📊 Verify Deployment

```bash
# Check pods
oc get pods -n odoo-crm -l app=odoo18

# View logs
oc logs deployment/odoo18 -n odoo-crm -f

# Check service
oc get svc -n odoo-crm

# Check route
oc get route -n odoo-crm
```

---

## 🐛 Troubleshooting

### "Application is not available"
1. Check pod status: `oc get pods -n odoo-crm -l app=odoo18`
2. View logs: `oc logs deployment/odoo18 -n odoo-crm`
3. Wait 2-5 minutes for initialization
4. Clear browser cache

### Pod in CrashLoopBackOff
```bash
# Check previous logs
oc logs deployment/odoo18 -n odoo-crm --previous

# Common issues:
# - PostgreSQL not reachable
# - Storage permission issues
# - Memory limits exceeded
```

### "Wrong login/password"
1. Use credentials: `admin` / `admin`
2. Access via: `/web/login` path
3. Ensure database is initialized

See **[DEPLOYMENT.md](./DEPLOYMENT.md)** for detailed troubleshooting.

---

## 🔄 Update Odoo Version

To deploy a different version (e.g., Odoo 19):

```bash
# Edit deploy-odoo18.sh
sed -i 's/odoo:18/odoo:19/g' deploy-odoo18.sh

# Or edit manifests/odoo-18.yaml
sed -i 's/image: odoo:18/image: odoo:19/g' manifests/odoo-18.yaml
```

---

## 📊 Scaling

```bash
# Scale to 3 replicas
oc scale deployment/odoo18 --replicas=3 -n odoo-crm

# Auto-scaling
oc autoscale deployment/odoo18 --min=1 --max=5 -n odoo-crm
```

---

## 💾 Backup & Restore

### Backup Database

```bash
oc exec postgresql-0 -n odoo-crm -- \
  env PGPASSWORD=odoo123456 \
  pg_dump -h localhost -U odoo -d odoo18 > odoo18-backup.sql
```

### Restore Database

```bash
oc exec -i postgresql-0 -n odoo-crm -- \
  env PGPASSWORD=odoo123456 \
  psql -h localhost -U odoo -d odoo18 < odoo18-backup.sql
```

---

## 🗑️ Cleanup

```bash
# Delete Odoo 18 deployment
oc delete deployment odoo18 -n odoo-crm

# Delete all resources
oc delete all -l app=odoo18 -n odoo-crm

# Delete storage
oc delete pvc odoo18-data-pvc -n odoo-crm
```

---

## 📚 Resources

- **Odoo Documentation**: https://www.odoo.com/documentation/18.0/
- **OpenShift Docs**: https://docs.openshift.com/
- **Kubernetes Docs**: https://kubernetes.io/docs/
- **Docker Hub Odoo**: https://hub.docker.com/_/odoo

---

## 📝 Features

- ✅ Automated deployment in 1 command
- ✅ Separate database (odoo18) per version
- ✅ Persistent storage (PVC)
- ✅ Proper security contexts for OKD
- ✅ Temporary volumes for sessions
- ✅ Health checks (readiness/liveness)
- ✅ Resource limits configured
- ✅ Works with OKD 4.10+

---

## 🤝 Contributing

Found a bug? Have a suggestion?
1. Open an issue
2. Create a pull request
3. Share feedback

---

## 📄 License

This project is licensed under LGPL-3.0 - Same as Odoo Community Edition

Odoo is a trademark of Odoo SA

---

## ⚠️ Support Notes

- **For OKD**: This deployment is tested on OKD 4.14
- **Restrictions**: OKD has restrictive security policies; we use `/tmp` for temporary data
- **PostgreSQL**: Assumes PostgreSQL is running in the same cluster
- **Database**: Each Odoo version uses a separate database (odoo17, odoo18, etc.)

---

## 🎯 Next Steps

1. ✅ Deploy Odoo (see Quick Start above)
2. 🔐 Change admin password
3. 📦 Install additional modules
4. ⚙️ Configure company information
5. 💾 Setup regular backups

---

**Last Updated**: 2026-04-08
**Status**: ✅ Production Ready
**Tested On**: OKD 4.14
**Odoo Version**: 18.0

---

## 💬 Questions?

See **[DEPLOYMENT.md](./DEPLOYMENT.md)** for detailed documentation.
