# AWX Configuration

## Job Templates

### K8s (kubeconfig-based, hosts: localhost)
| ID | Name | Playbook | Vars |
|----|------|----------|------|
| 9 | K8s节点检查 | k8s_node_check.yml | - |
| 27 | K8s集群健康检查 | k8s_cluster_health.yml | - |
| 28 | K8s工作负载诊断 | k8s_workload_diagnostics.yml | namespace |
| 29 | K8s Pod日志查看 | k8s_pod_logs.yml | namespace, pod_name, container_name, tail_lines |
| 30 | K8s资源使用率 | k8s_resource_top.yml | namespace |
| 31 | K8s工作负载重启 | k8s_rollout_restart.yml | namespace, workload_kind, workload_name, dry_run |
| 32 | K8s工作负载扩缩容 | k8s_scale_workload.yml | namespace, workload_kind, workload_name, replicas, dry_run |
| 33 | K8s API最小测试 | k8s_api_minimal_test.yml | - |

### VMware vSphere (hosts: localhost)
| ID | Name | Playbook | Vars |
|----|------|----------|------|
| 34 | VMware vCenter概览 | vmware_info.yml | - |
| 35 | VMware虚拟机列表 | vmware_vm_list.yml | - |
| 36 | VMware宿主机信息 | vmware_host_info.yml | - |
| 37 | VMware虚拟机电源 | vmware_vm_power.yml | vm_name, state |
| 38 | VMware虚拟机快照 | vmware_vm_snapshot.yml | vm_name, action, snap_name |

### Other (SSH-based)
| ID | Name | Playbook |
|----|------|----------|
| 7 | 系统巡检 | system_check.yml |
| 8 | 安全检查 | security_check.yml |
| ... | ... | ... |

## Credentials
| ID | Name | Type |
|----|------|------|
| 1 | Lab SSH Key | Machine (SSH) |
| 2 | K8s Cluster Kubeconfig | Kubernetes Kubeconfig |
| 3 | K8s API Token | K8s API Bearer Token |
| 4 | Tzhu SSH Key | Machine (SSH) |
| 5 | vCenter Admin | VMware vCenter |

## Inventories
| ID | Name | Hosts |
|----|------|-------|
| 1 | Lab主机 | 10.0.0.102, 10.0.0.136, 10.0.0.141, 10.0.0.142, 10.0.0.150 |
| 2 | K8s集群 | 10.0.0.141, 10.0.0.142, 10.0.0.150 |
| 3 | VMware | localhost |

## Execution Environments
| ID | Name | Image |
|----|------|-------|
| 3 | AWX EE | swr.cn-north-4.myhuaweicloud.com/ddn-k8s/quay.io/ansible/awx-ee:24.6.1 |
| 1 | AWX EE (latest) | quay.io/ansible/awx-ee:latest |

## Key Config Notes
- All K8s & VMware templates: become_enabled=false, EE=3
- K8s credential: K8s Cluster Kubeconfig (id=2) injects KUBECONFIG env var
- VMware credential: vCenter Admin (id=5) injects VMWARE_HOST/USER/PASSWORD env vars
