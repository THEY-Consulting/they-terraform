# PostgreSQL with Microsoft Entra-only sign-in

This example creates an empty PostgreSQL database named `example` in the `they-dev` resource group. It assigns the signed-in Azure CLI user as the Entra administrator. The server accepts connections from any IP address and requires Entra authentication.

## Run the Terraform tests

From this directory, run:

```sh
terraform init -backend=false
terraform test
```

The tests use a mocked Azure provider to check the administrator assignment, Entra-only configuration, customer-managed key inputs, and password defaults.

## Verify a live sign-in

With your usual example backend credentials and Azure CLI user session, deploy from this directory in your example workspace.

```sh
terraform init
terraform apply
```

Connect using that user's Entra token.

```sh
PGPASSWORD="$(az account get-access-token --resource-type oss-rdbms --query accessToken -o tsv)" \
PGSSLMODE=require psql --no-password --host="$(terraform output -raw server_fqdn)" \
  --username="$(terraform output -raw admin_login)" --dbname=example \
  --command='SELECT current_user, current_database();'
```

A successful query returns your user principal name and `example`. Run `terraform destroy` in the same workspace to remove the server and database. [Microsoft Entra sign-in for Azure PostgreSQL](https://learn.microsoft.com/en-us/azure/postgresql/security/security-entra-configure)
