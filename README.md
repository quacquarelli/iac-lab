# IaC: GitHub Actions + Terragrunt/OpenTofu su Azure

Un repository per cliente (un tenant Azure). Ciclo plan -> approvazione -> apply su Azure,
con login OIDC (nessuna password). Tutte le pipeline partono solo a mano.

```
.github/workflows/build-image.yml        build e push dell'immagine IaC su ghcr.io
.github/workflows/update-versions.yml    PR con le nuove versioni di OpenTofu e Terragrunt
.github/workflows/deploy-<progetto>.yml  plan, approvazione, apply, destroy, drift, import
docker/Dockerfile                        OpenTofu + Terragrunt + Azure CLI
<Subscription>/root.hcl                  valori della subscription, backend dello state, provider
<Subscription>/<progetto>/<env>/<modulo>/terragrunt.hcl   un file per modulo (moduli pubblici AVM)
```

## Regole
- L'apply non parte mai da solo: aspetta sempre l'approvazione sull'environment GitHub del progetto.
- Un environment GitHub per progetto (stesso nome del progetto), con Required reviewers.
  Se manca o non ha reviewer, il run si ferma prima del plan.
- `prod` si lancia solo dal branch `main`.

## Nuovo cliente
1. Azure: storage account dello state (container `tfstate`), app registration con una
   federated credential sul repository, ruoli Contributor sulla subscription e
   Storage Blob Data Contributor sullo storage.
2. GitHub: subject OIDC del repository impostato a `repo`
   (`gh api --method PUT repos/<owner>/<repo>/actions/oidc/customization/sub -F use_default=false -f 'include_claim_keys[]=repo'`),
   poi copia `sub_claim_prefix` nella federated credential.
3. Secret `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`; variable `IAC_IMAGE`.
4. Rinomina la cartella della subscription e compila il blocco `# ! SUBSCRIPTION` di `root.hcl`.
5. Actions > Build IaC image > Run workflow; rendi pubblico il package `iac-runner`.

## Nuovo progetto
1. Copia `deploy-demo.yml` in `deploy-<progetto>.yml` e cambia le tre righe `# ! PROGETTO`.
2. Crea la cartella `<Subscription>/<progetto>/<env>/<modulo>/`.
3. Crea su GitHub l'environment `<progetto>` con Required reviewers.

## Nuovo environment
1. Aggiungilo alla riga `# ! ENVIRONMENT` del workflow del progetto.
2. Crea la cartella `<Subscription>/<progetto>/<env>/`.
