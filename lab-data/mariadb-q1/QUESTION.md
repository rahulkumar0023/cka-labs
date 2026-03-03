# CKA Scenario: MariaDB Deployment deleted, PV retained for reuse

The lab is already prepared for you.

- One PersistentVolume exists and is retained for reuse
- The MariaDB Deployment was deleted from the `mariadb` namespace
- Only one PV exists in the cluster for this exercise

## Your task

1. Create a PersistentVolumeClaim named `mariadb` in the `mariadb` namespace.
2. The PVC spec must use:
   - `accessModes: ReadWriteOnce`
   - `storage: 250Mi`
3. Edit `~/mariadb-deploy.yaml` so it uses the PVC you created.
4. Apply the updated manifest.
5. Verify the MariaDB Deployment becomes ready and stable.

## Useful checks

- `kubectl get pv`
- `kubectl get pvc -n mariadb`
- `kubectl get deploy,pods -n mariadb`
