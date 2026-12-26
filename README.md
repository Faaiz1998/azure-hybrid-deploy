# Azure Hybrid Deployment (personal project)

Jenkins builds a small web app, stores each version in Azure Storage and deploys it to a Linux (Nginx) and a Windows (IIS) server behind a load balancer. A failed health check rolls that server back. The build and deploy is also implemented as an **Azure DevOps** pipeline.

## Architecture

```mermaid
flowchart LR
  Git[GitHub] --> J[Jenkins in Docker on laptop]
  J -->|versioned package| S[(Azure Storage)]
  J -->|SSH deploy| L[Linux VM: Nginx]
  J -->|SSH deploy| W[Windows VM: IIS]
  User[Browser] --> LB[Azure Load Balancer 80/443]
  LB --> L
  LB --> W
  KV[Key Vault] -->|managed identity| L
  KV -->|managed identity| W
  L --> LA[Log Analytics]
  W --> LA
  LB --> M[Azure Monitor alert]
```

## What is here

| Path | Contents |
|---|---|
| `terraform/` | Network, VMs, load balancer, storage, Key Vault, alert, logs, budget. Remote state in Azure |
| `Jenkinsfile`, `vars/`, `jenkins/` | Pipeline, shared library, Jenkins image |
| `scripts/` | Server setup, deploy with rollback, TLS, Key Vault, backup and restore |
| `azure-pipelines.yml` | The same build and deploy in Azure DevOps |
| `app/` | The web page and health file |

## Pipeline

Build → Test → Package → Publish → Deploy. Builds are started manually. `SIMULATE_FAILURE` tests the rollback.

The same build and deploy also runs in **Azure DevOps** (`azure-pipelines.yml`) on a self-hosted agent. That version keeps the package as a pipeline artifact and has no failure switch.

## Security

- Ports 22, 80 and 443 are open only to one IP
- Jenkins can write to one storage container only
- VMs read Key Vault secrets with managed identities
- HTTPS uses a private certificate authority, as for an internal service

## Run it

Needs Azure CLI, Terraform, Docker and SSH keys.

1. `bash scripts/bootstrap-state.sh` (once)
2. Create `terraform/terraform.tfvars` with `alert_email`, `my_ip_cidr` and `jenkins_object_id`
3. `terraform init -backend-config=backend.hcl && terraform apply` (on a first apply, create the VM identities first with `-target`)
4. Run the server setup, TLS and Key Vault scripts
5. Build and run Jenkins from `jenkins/Dockerfile`, then add credentials, the shared library and the pipeline job

VM IPs, the storage account name and the state settings are specific to my deployment; change them for yours.

## Proof

![Pipeline](docs/images/pipeline.png)
![Versioned packages](docs/images/artifacts.png)
![Rollback](docs/images/rollback.png)
![Azure DevOps deploy](docs/images/azure-devops.png)
![Load balancing](docs/images/lb-mixed.png)
![Failover](docs/images/failover.png)
![HTTPS](docs/images/https.png)
![Alert](docs/images/alert.png)
![Logs](docs/images/logs.png)
![Restore](docs/images/restore.png)
![Merge conflict](docs/images/conflict.png)

Failures and fixes are in [RUNBOOK.md](RUNBOOK.md).

## Limitations and improvements

- If Linux succeeds and Windows fails, the servers run different versions
- The health probe checks `health.txt`, not the home page
- Server IPs are hard-coded in the pipeline and scripts
- Server setup, TLS and Key Vault scripts are run by hand
- No webhook trigger, approval step or zero-downtime guarantee
- VMs have public IPs; production would use private subnets and a bastion
