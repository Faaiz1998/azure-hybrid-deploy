# Troubleshooting Runbook

## First checks

| Question | Command |
|---|---|
| Does the site answer? | `curl -v http://<host>/health.txt` |
| Does the name resolve? | `dig +short <site name>` |
| Linux service running? | `systemctl status nginx` |
| Recent service logs? | `journalctl -u nginx -n 50` |
| Port listening? | `sudo ss -tlnp` |
| CPU and memory? | `top` |
| Windows service and port? | `Get-Service W3SVC`; `Get-NetTCPConnection -LocalPort 80` |
| Are both VMs sending logs? | `Heartbeat \| summarize max(TimeGenerated) by Computer` |

## Failure tests

| What I broke | What I saw | Fix |
|---|---|---|
| Stopped Nginx | Load balancer sent all traffic to IIS | `sudo systemctl start nginx` |
| Stopped Nginx with the alert on | Alert fired, later resolved. No email at first: the address was not verified | Start Nginx, verify the address |
| Deployed a bad version | Health check failed, server rolled back | None needed |
| Deleted `index.html` on both | Default Nginx and IIS pages | `scripts/restore.sh <backup>` |

## Problems met while building

| Symptom | Cause | Fix |
|---|---|---|
| `AADSTS530035` on Azure CLI | Security defaults blocked the sign-in | Browser login with `az login` |
| SSH times out | My public IP changed | Update `my_ip_cidr`, `terraform apply` |
| Jenkins: `error in libcrypto` | Private key pasted incompletely | Paste again with the final newline |
| Terraform: missing `principal_id` | VM identities did not exist yet | Apply the VMs with `-target`, then apply all |
| `docker: Input/output error` | Docker Desktop stopped or still starting | Start it and retry |
| `git pull` disconnected after a merge | Passing SSH error | Pull again |
| Azure DevOps: `Permission denied (publickey)` | `ssh-askpass` missing on the agent, so the key was never loaded | Load the key in the deploy step with a temporary askpass script |
