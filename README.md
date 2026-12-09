# Kubernetes Lab as Code (Ansible)

Rebuild a 4-node Kubernetes cluster on VMware with one command:

    ansible-playbook playbooks/site.yml

## Architecture
| Host    | IP              | Role                     |
|---------|-----------------|--------------------------|
| master  | 192.168.142.100 | Kubernetes control plane |
| redhat1 | 192.168.142.101 | Worker                   |
| redhat2 | 192.168.142.102 | Worker                   |
| redhat3 | 192.168.142.103 | NFS server               |

Stack: RHEL 9, Ansible, kubeadm, containerd, Calico (VXLAN), NFS.

## Roles
- common: /etc/hosts from inventory, chrony time sync
- kubernetes: swap off, kernel modules, sysctl, SELinux/firewalld lab settings
- containerd: Docker CE repo, containerd with systemd cgroup driver
- k8s_packages: Kubernetes repo, kubelet/kubeadm/kubectl
- nfs_client / nfs_server: NFS packages, export /srv/nfs/k8s
- control_plane: kubeadm init, kubeconfig, Calico operator and pod CIDR
- workers: kubeadm join using a freshly generated token
- workloads: applies the manifests in files/

## Design decisions
- Calico instead of Flannel, because it enforces NetworkPolicy.
- Idempotent tasks (stat checks, `creates:`), safe to re-run.
- SELinux permissive and firewalld off are lab shortcuts; production would
  keep SELinux enforcing and open only the required ports.

## Security work
- Namespace `lab` with Pod Security `baseline` enforced, `restricted` warned
- RBAC: read-only Role for pods/services bound to a ServiceAccount
- NetworkPolicy: default deny, allow DNS egress and same-namespace traffic
- NFS PersistentVolume/Claim backed by the NFS server

## Usage
1. SSH keys from the master to every node
2. `ansible-galaxy collection install -r requirements.yml`
3. `ansible all -m ping`
4. `make up` to build, `make rebuild` to tear down and rebuild

## Evidence
See docs/: nodes.txt, pods.txt, security-storage.txt, second-run.txt
(repeatability), functional-tests.txt (NFS and NetworkPolicy tests),
rebuild.txt (teardown and rebuild).

## Limitations / next steps
- Single control plane node
- firewalld disabled and SELinux permissive for the lab
- Terraform (vSphere) for VM creation is a possible next step
