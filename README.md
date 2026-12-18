# IaC Lab: GitHub Actions + Terragrunt/OpenTofu su Azure

Ciclo completo plan -> approvazione -> apply su Azure, a costo zero, con login OIDC (nessun secret).

```
.github/workflows/build-image.yml   build e push dell'immagine IaC su ghcr.io (manuale)
.github/workflows/terragrunt.yml    plan, approvazione, apply o destroy (manuale)
.github/workflows/update-versions.yml  PR con le nuove versioni di OpenTofu e Terragrunt (manuale)
docker/Dockerfile                   OpenTofu + Terragrunt + Azure CLI
config/<env>.env                    configurazione per environment
Labgitquacqua/root.hcl              nomi, backend e provider comuni (una cartella per subscription)
Labgitquacqua/<progetto>/<env>/<modulo>/  un terragrunt.hcl per modulo (moduli pubblici AVM)
```

Avvio rapido:

1. Su Azure, a mano dal portale: resource provider, storage account dello state con container `tfstate`,
   app registration con due federated credential (environment `dev-plan` e `dev`), ruoli Contributor
   sulla subscription e Storage Blob Data Contributor sullo storage.
2. Modifica `config/dev.env` (prefisso e nomi univoci) e fai push su `main`.
3. Su GitHub: Variables `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `IAC_IMAGE`; environment `dev-plan` (senza reviewer) e `dev` (con required reviewer).
4. Actions > Build IaC image > Run workflow, poi rendi pubblico il package `iac-runner`.
5. Actions > Terragrunt deploy > Run workflow.

La procedura completa è nella documentazione del lab.
