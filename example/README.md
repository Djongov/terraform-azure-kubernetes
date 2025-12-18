# Example

cd to this directory. Examine the main.tf and dev.tfvars files. They are providing an example to directly deploy resources defined by this module.

## Prerequisits

- Have a Key Vault ready
- Have a ACR (Azure Container Registry) ready

## Version

Terraform 10.0.5

## Authentication

Just your az login or with service principal credentials via export:

```powershell
$Env:ARM_CLIENT_ID = ""
$Env:ARM_CLIENT_SECRET = ""
$Env:ARM_SUBSCRIPTION_ID = ""
$Env:ARM_TENANT_ID = ""
```

```bash
export ARM_CLIENT_ID=""
export ARM_CLIENT_SECRET = ""
export ARM_SUBSCRIPTION_ID = ""
export ARM_TENANT_ID = ""
```

## Terraform testing example

```bash
terraform init
```

```bash
terraform plan -var-file dev.tfvars -out dev.plan
```

```bash
terraform apply "dev.plan"
```

```bash
terraform destroy -var-file dev.tfvars
```

## Real life scenario

```bash
terraform init
```

```bash
terraform workspace new dev
```

```bash
terraform workspace select dev
```

```bash
terraform plan -out dev.plan -var-file dev.tfvars
```

```bash
terraform apply "dev.plan"
```

```bash
terraform destroy -var-file dev.tfvars
```
