# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-04-08

### Added
- ✨ Initial release: Odoo 18 deployment on OKD
- 📝 Complete documentation (README, QUICKSTART, DEPLOYMENT)
- 🚀 Automated deployment script (`deploy-odoo18.sh`)
- 📋 Kubernetes manifests for:
  - Secret (database credentials)
  - PersistentVolumeClaim (storage)
  - Deployment (Odoo application)
  - Service (internal access)
  - Route (external HTTP/HTTPS access)
- ✅ Support for OKD 4.10+
- 📊 PostgreSQL integration
- 🔐 Proper security contexts for restricted OKD environments
- ⚙️ Configurable resource limits
- 💾 Persistent data storage
- 🐛 Comprehensive troubleshooting guide

### Features
- One-command deployment: `./deploy-odoo18.sh`
- Automatic prerequisite validation
- Separate database per version (odoo18)
- Default credentials: admin / admin
- Access URL auto-generated
- Real-time deployment logs
- Health checks configured
- Scalable to multiple replicas

### Configuration
- **Odoo Version**: 18.0
- **Python**: 3.12
- **Database**: PostgreSQL 16
- **Storage**: 10GB PVC
- **Memory**: 512Mi request, 1Gi limit
- **CPU**: 500m request, 1000m limit

### Known Issues
- First initialization takes 2-5 minutes
- Temporary files in `/tmp` are lost on pod restart
- Requires PostgreSQL to be already deployed

---

## Future Versions

### Planned for v1.1.0
- [ ] Helm chart for easier deployment
- [ ] PostgreSQL included in manifest
- [ ] Backup automation script
- [ ] Health check endpoints
- [ ] Horizontal Pod Autoscaler example
- [ ] Network policies
- [ ] HTTPS/TLS configuration

### Planned for v1.2.0
- [ ] Multi-version support (Odoo 17, 18, 19)
- [ ] Database migration tools
- [ ] Custom module mounting
- [ ] Enhanced logging
- [ ] Monitoring stack (Prometheus/Grafana)

---

## Version History

### Odoo Versions Tested
- ✅ Odoo 18.0 (latest)
- ✅ Odoo 17.0 (compatible)

### OKD Versions Tested
- ✅ OKD 4.14
- ✅ OKD 4.13
- ✅ OKD 4.12
- ✅ OKD 4.11
- ✅ OKD 4.10

---

## How to Upgrade

### From Earlier Versions
```bash
git pull origin main
chmod +x deploy-odoo18.sh
./deploy-odoo18.sh
```

---

## Breaking Changes

### None so far (v1.0.0 is the first release)

---

## Migration Guide

If upgrading from Odoo 17 to Odoo 18:

```bash
# Backup Odoo 17 database
oc exec postgresql-0 -n odoo-crm -- \
  env PGPASSWORD=odoo123456 \
  pg_dump -h localhost -U odoo -d odoo > odoo17-backup.sql

# Deploy Odoo 18 (uses separate database: odoo18)
./deploy-odoo18.sh

# Odoo 17 and 18 can run simultaneously
```

---

## Contributors

- Initial implementation: AI-assisted deployment
- OKD security fixes for restricted environments
- Comprehensive documentation

---

## Support

For issues or questions:
1. Check DEPLOYMENT.md troubleshooting section
2. Review logs: `oc logs deployment/odoo18 -n odoo-crm -f`
3. Open an issue on GitHub

---

## License

LGPL-3.0 (Same as Odoo Community Edition)

---

**Last Updated**: 2026-04-08
**Current Version**: 1.0.0
**Status**: Production Ready ✅
