# AWX 国内环境部署指南

本文档说明如何使用本目录下的 Helm chart 在 Kubernetes 中部署 AWX。
该 chart 基于 AWX Operator 2.19.1 和 AWX 24.6.1，默认适配国内网络环境：
不依赖 GitHub remote，不部署内置 PostgreSQL，镜像默认使用本地 registry 和华为云镜像源。

## 1. 架构说明

默认部署内容：

- AWX Operator：负责创建和维护 AWX 的 web/task/migration/service/secret/configmap 等资源。
- AWX web：提供 Web UI 和 API。
- AWX task：负责任务调度、receptor、execution environment。
- Redis sidecar：由 Operator 放在 web/task Pod 内，通过 Unix socket 给 AWX 使用。
- 外部 PostgreSQL：默认使用已有数据库，不在集群内创建 PostgreSQL。

默认不启用：

- 内置 PostgreSQL。
- projects PVC 持久化。
- Ingress。
- metrics utility。

## 2. 前置条件

Kubernetes 环境需要已经可用：

```bash
kubectl get nodes
helm version
```

默认命名空间：

```text
awx
```

默认访问端口：

```text
NodePort 31080
```

默认外部 PostgreSQL：

```text
host: 10.0.0.102
port: 5432
database: awx
username: awx
password: awxpass
sslmode: prefer
```

部署前建议确认数据库能从集群节点或 Pod 网络访问。

## 3. 镜像清单

默认 values 使用以下镜像：

```text
10.0.0.141:30500/quay.io/ansible/awx-operator:2.19.1
10.0.0.141:30500/quay.io/ansible/awx:24.6.1
swr.cn-north-4.myhuaweicloud.com/ddn-k8s/quay.io/ansible/awx-ee:24.6.1
swr.cn-north-4.myhuaweicloud.com/ddn-k8s/docker.io/redis:7
```

注意：不要把 Redis 改成 `quay.io/opstree/redis`。AWX Operator 生成的配置要求 Redis 按 `/etc/redis.conf` 启动并创建：

```text
/var/run/redis/redis.sock
```

`opstree/redis` 有自己的 entrypoint 包装逻辑，会忽略 Operator 传入的 Redis 配置，导致 AWX 报：

```text
Error 2 connecting to unix socket: /var/run/redis/redis.sock. No such file or directory
```

## 4. 配置 values

默认配置文件：

```bash
/opt/github/awx/values.yaml
```

常改项如下：

```yaml
awx:
  adminUser: admin
  adminPassword: Admin@123
  serviceType: nodeport
  nodePort: 31080

postgres:
  host: 10.0.0.102
  port: "5432"
  database: awx
  username: awx
  password: awxpass
  sslmode: prefer
```

如果复用已有 AWX 数据库，`awx.secretKey` 必须保持与旧部署一致。否则数据库里已加密的凭据可能无法解密。

## 5. 安装

执行：

```bash
helm upgrade --install awx-cn /opt/github/awx \
  -n awx \
  --create-namespace
```

本 chart 已包含 CRDs：

```text
crds/awx.ansible.com_awxs.yaml
crds/awx.ansible.com_awxbackups.yaml
crds/awx.ansible.com_awxrestores.yaml
crds/awx.ansible.com_awxmeshingresses.yaml
```

Helm 会在模板资源前安装 CRDs。

## 6. 验证

查看资源：

```bash
kubectl -n awx get deploy,pod,svc,awx -o wide
```

期望结果：

```text
deployment.apps/awx-operator-controller-manager   1/1
deployment.apps/awx-web                           1/1
deployment.apps/awx-task                          1/1
pod/awx-web-...                                   3/3 Running
pod/awx-task-...                                  4/4 Running
service/awx-service                               NodePort 80:31080/TCP
```

验证 API：

```bash
curl http://10.0.0.150:31080/api/v2/ping/
```

正常会返回类似：

```json
{
  "ha": false,
  "version": "24.6.1",
  "active_node": "awx-web-...",
  "instances": [...]
}
```

登录：

```text
URL: http://10.0.0.150:31080
username: admin
password: Admin@123
```

## 7. 常用运维命令

查看 Operator 日志：

```bash
kubectl -n awx logs deploy/awx-operator-controller-manager --tail=200
```

查看 web 日志：

```bash
kubectl -n awx logs deploy/awx-web -c awx-web --tail=200
```

查看 task 日志：

```bash
kubectl -n awx logs deploy/awx-task -c awx-task --tail=200
```

查看 AWX instance：

```bash
kubectl -n awx exec deploy/awx-task -c awx-task -- awx-manage list_instances
```

清理旧 instance：

```bash
kubectl -n awx exec deploy/awx-task -c awx-task -- \
  awx-manage deprovision_instance --hostname <old-hostname>
```

## 8. 升级或修改配置

修改 `values.yaml` 后执行：

```bash
helm upgrade awx-cn /opt/github/awx -n awx
```

查看渲染结果但不应用：

```bash
helm template awx-cn /opt/github/awx -n awx
```

检查 chart：

```bash
helm lint /opt/github/awx
```

## 9. 卸载

卸载 Helm release：

```bash
helm uninstall awx-cn -n awx
```

CRDs 默认不会被 Helm 自动删除。如需删除 CRDs：

```bash
kubectl delete crd awxs.awx.ansible.com
kubectl delete crd awxbackups.awx.ansible.com
kubectl delete crd awxrestores.awx.ansible.com
kubectl delete crd awxmeshingresses.awx.ansible.com
```

删除命名空间会删除 AWX 相关资源：

```bash
kubectl delete namespace awx
```

外部 PostgreSQL 数据不会被 Helm 删除。

## 10. 本次排障结论

原手写部署失败原因：

- Redis protected mode 或镜像 entrypoint 行为导致 AWX 不能正常连接 Redis。
- 手写 `awx-task` 缺少 Operator 生成的 K8s 模式配置，实例注册失败。
- 使用 `opstree/redis` 配 Operator 时，Redis 没有创建 `/var/run/redis/redis.sock`。

最终稳定方案：

- 使用 AWX Operator 管理 AWX。
- PostgreSQL 使用外部已有数据库。
- Redis 使用普通 `redis:7` 镜像。
- AWX EE 使用国内镜像源。
- Operator 镜像放入本地 registry，避免运行时访问 quay.io。
