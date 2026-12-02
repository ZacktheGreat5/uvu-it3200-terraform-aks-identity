# UVU IT 3200: AKS, ACR, and Identity with Terraform

Terraform deploys an Azure resource group, an AKS cluster (Entra ID + Azure RBAC for Kubernetes),
a private Azure Container Registry, a dedicated Entra service principal, and the role assignments
that connect them. A sample app is then deployed from the private registry.

## Repository layout

| Path | Purpose |
|---|---|
| `terraform/` | Terraform for the resource group, AKS, ACR, service principal, and role assignments |
| `k8s/` | Kubernetes manifests (namespace, deployment, service) |
| `docs/` | Identity and permissions documentation |

## Prerequisites

- Azure subscription where you can create AKS and ACR resources
- Permission to create Entra applications and Azure role assignments
- Terraform >= 1.5, Azure CLI, kubectl, kubelogin

## Setup

1. Sign in and register the providers:
   ```
   az login
   az provider register --namespace Microsoft.ContainerService
   az provider register --namespace Microsoft.ContainerRegistry
   ```
2. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars` and set:
   - `subscription_id`: your subscription ID
   - `student_name`: lowercase letters and digits only (used in resource names)
   - Optionally `location` and `node_vm_size` if the defaults are restricted on your subscription
3. Deploy:
   ```
   cd terraform
   terraform init
   terraform validate
   terraform plan -out tfplan
   terraform apply tfplan
   ```

## Toggles

| Variable | Default | Purpose |
|---|---|---|
| `enable_sp_aks_roles` | `false` | Grants the service principal its AKS roles (set `true` for Part 5) |
| `enable_user_admin` | `false` | TEMPORARY Cluster Admin for a personal user, needs `user_object_id` |

## Deploy the application

1. Import an image into the registry (as a user with registry write access):
   ```
   az acr import --name <acr-name> --source mcr.microsoft.com/azuredocs/aks-helloworld:v1 --image aks-helloworld:v1
   ```
2. Create the namespace once with an admin identity: `kubectl apply -f k8s/namespace.yaml`
3. Edit the image name in `k8s/deployment.yaml` to match your registry, then deploy:
   ```
   kubectl apply -f k8s/deployment.yaml
   kubectl apply -f k8s/service.yaml
   ```
4. Open the app: `kubectl port-forward service/helloworld 8080:80 -n demo-app`, then browse to http://localhost:8080

## Authenticating as the service principal

Secrets are never committed. Read them from Terraform output into environment variables:
```
terraform output -raw sp_client_secret
```
Then use `az login --service-principal`, `az aks get-credentials`, and
`kubelogin convert-kubeconfig -l spn` with `AAD_SERVICE_PRINCIPAL_CLIENT_ID` and
`AAD_SERVICE_PRINCIPAL_CLIENT_SECRET` set.

## Security notes

- The client secret is a temporary lab credential (7 days) and is stored in Terraform state, so state files are git-ignored and never committed.
- ACR admin user is disabled; access is identity-based only.
- No Owner or Cluster Admin role is assigned to the service principal.

## Cleanup

```
cd terraform
terraform destroy
```
