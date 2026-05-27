# AWX China-Friendly Helm Chart

This chart installs AWX through AWX Operator 2.19.1, pinned to AWX 24.6.1.
It is designed for environments where GitHub/quay.io/docker.io access is slow
or blocked.

## What This Deployment Uses

- AWX Operator: `10.0.0.141:30500/quay.io/ansible/awx-operator:2.19.1`
- AWX app: `10.0.0.141:30500/quay.io/ansible/awx:24.6.1`
- AWX EE: `swr.cn-north-4.myhuaweicloud.com/ddn-k8s/quay.io/ansible/awx-ee:24.6.1`
- Redis: `swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/redis:7`
- PostgreSQL: external, defaulting to `10.0.0.102:5432/awx`

Do not use `quay.io/opstree/redis` with AWX Operator. That image wraps Redis
with its own entrypoint and does not honor the Operator-provided
`/etc/redis.conf`; AWX expects Redis to create `/var/run/redis/redis.sock`.

## Install

```bash
helm upgrade --install awx-cn /opt/github/awx -n awx --create-namespace
```

CRDs are included in `crds/` and are installed by Helm before templates.

## Verify

```bash
kubectl -n awx get deploy,pod,svc,awx
curl http://10.0.0.150:31080/api/v2/ping/
```

Default login from `values.yaml`:

```text
username: admin
password: Admin@123
```

## Notes From This Deployment

The original hand-written AWX Deployment failed for two independent reasons:

- Redis protected mode/entrypoint behavior prevented AWX from reaching Redis.
- `awx-task` was not configured as an AWX Kubernetes install and failed
  instance registration.

The Operator deployment fixed those by generating the expected K8s settings,
instance registration, Redis socket configuration, services, migrations, and
task/web deployments.
