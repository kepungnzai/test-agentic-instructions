# Azure Storage Account - Terraform Module

Production-ready Terraform module that provisions an Azure Storage Account
(plus blob containers, file shares, queues, tables, and optional
diagnostics), wired to a 3-workflow GitHub Actions CI/CD pipeline that
strictly follows the project's `instructions.md` rules:

| Rule | Where it's enforced |
|------|---------------------|
| 1. Directory structure | All Terraform lives under `infrastructure/`; workflows under `.github/workflows/` |
| 2. `.tfvars`-only variable passing | `terraform plan/apply` always use `-var-file=environments/<env>.tfvars` |
| 3. Three distinct workflows | `terraform-plan.yml`, `terraform-apply.yml`, `terraform-destroy-plan.yml` |
| 4. `-detailed-exitcode` no-op optimization | `terraform-plan.yml` branches on exit code 0/2/>2 |
| 5. Safe `terraform import` | `terraform-apply.yml` re-validates with `plan -detailed-exitcode` after import |
| 6. Manual approval gate | `terraform-apply.yml` binds to a GitHub `environment:` per target |

---

## 📁 Repository layout

```
.
├── infrastructure/
│   ├── main.tf              # Storage account, containers, shares, queues, tables
│   ├── variables.tf         # Typed & validated input variables
│   ├── outputs.tf           # Useful outputs (endpoints, keys, IDs)
│   ├── provider.tf          # Provider + backend (commented) configuration
│   ├── environments/
│   │   ├── dev.tfvars       # LRS, no CMK, open network
│   │   ├── test.tfvars      # ZRS, no CMK, open network
│   │   ├── sit.tfvars       # GZRS, CMK enabled, default-deny network
│   │   └── prod.tfvars      # GZRS, CMK enabled, default-deny network, 90-day soft delete
│   └── README.md            # ← you are here
└── .github/
    └── workflows/
        ├── terraform-plan.yml            # PR + push + manual: plan, detect changes
        ├── terraform-apply.yml           # Manual: apply (with environment approvals)
        └── terraform-destroy-plan.yml    # Manual: plan destruction only
```

---

## 🔧 What gets created

For every environment the module creates:

- **1 × `azurerm_storage_account`** with:
  - HTTPS-only, TLS 1.2 minimum
  - Optional CMK encryption (user-assigned identity + Key Vault key) — required in `sit` and `prod`
  - Network ACLs (default-deny in `sit`/`prod`)
  - Blob versioning, change feed, soft-delete (7 / 14 / 30 / 90 days)
- **N × `azurerm_storage_container`** (private by default)
- **N × `azurerm_storage_share`** (configurable quota in GB)
- **N × `azurerm_storage_queue`**
- **N × `azurerm_storage_table`**
- **1 × `azurerm_monitor_diagnostic_setting`** (only if `log_analytics_workspace_id` is set)
- A `random_string` suffix to guarantee global uniqueness of the storage account name

---

## 🚀 Local usage (no CI)

```bash
cd infrastructure

# Init against your own backend (or comment out the backend block for local state)
terraform init \
  -backend-config="resource_group_name=rg-tfstate-aue" \
  -backend-config="storage_account_name=sttfstateexample" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=storage-account.tfstate"

# Validate
terraform validate

# Plan for a specific environment (NEVER use -var inline; use tfvars only)
terraform plan \
  -var-file=environments/dev.tfvars \
  -out=tfplan

# Apply
terraform apply tfplan
```

> **Rule 2 reminder:** DO NOT pass variables with `-var key=value`. Use
> only `-var-file=environments/<env>.tfvars`.

---

## 🔁 CI/CD workflows

### 1. `terraform-plan.yml` — Plan & change detection

- **Triggers:** pull requests, pushes to `main`, and `workflow_dispatch`.
- **No-op optimization:** uses `terraform plan -detailed-exitcode` and
  branches on the exit code:
  - `0` → no changes, short-circuits (no PR comment, no auto-apply).
  - `2` → changes detected → uploads plan artifact, comments on PR, and
    (on push to `main`, non-prod only) auto-triggers `terraform-apply.yml`.
  - `>2` → error, fails the workflow.
- **Outputs:** `tfplan-<env>` artifact, PR comment, optional auto-apply.

### 2. `terraform-apply.yml` — Apply (with manual approval)

- **Trigger:** `workflow_dispatch` only.
- **Manual approval gate:** the job binds to
  `environment: ${{ inputs.environment }}`, which is configured in
  repository settings with `required_reviewers`. The `prod` environment
  should require **2+ reviewers** and a **wait timer** (e.g. 5 min).
- **Import support:** if you provide `import_address` + `import_id`
  inputs, the workflow runs `terraform import` then validates with
  `plan -detailed-exitcode` and refuses to apply if the imported
  resource does not match the configuration exactly.
- **Re-uses plan:** if a `plan_artifact_name` is supplied (from
  `terraform-plan.yml`), the apply operates on the approved plan.

### 3. `terraform-destroy-plan.yml` — Plan destruction only

- **Trigger:** `workflow_dispatch` only.
- **Never destroys automatically.** It only generates a destroy plan,
  saves it to the `destroy-plan-<env>` artifact, and produces a summary
  in the GitHub Actions step summary.
- **Manual approval gate:** same `environment:` binding as apply.
- **To actually destroy:** an operator must review the artifact and
  then run `terraform destroy` manually (local or a separate one-off
  pipeline). The destroy step is intentionally NOT automated.

---

## 🔐 Required GitHub configuration

### Secrets

| Secret | Required for | Notes |
|---|---|---|
| `AZURE_CLIENT_ID` | OIDC **or** SP auth | App registration / UAMI client ID |
| `AZURE_TENANT_ID` | OIDC **or** SP auth | Azure AD tenant |
| `AZURE_SUBSCRIPTION_ID` | OIDC **or** SP auth | Target subscription |
| `AZURE_CLIENT_SECRET` | SP auth only | Not needed if using OIDC |
| `TF_API_TOKEN` | Terraform Cloud only | TFC user/API token |
| `USE_OIDC` (env) | OIDC switching | Set repo variable `USE_OIDC=true` to prefer OIDC |

### Environments

Create four environments in **Settings → Environments**:

| Environment | Required reviewers | Wait timer |
|---|---|---|
| `dev`  | 0 (auto-apply) | 0 min |
| `test` | 1+ | 0 min |
| `sit`  | 1+ | 0 min |
| `prod` | 2+ | 5 min (recommended) |

### Backend

The `provider.tf` ships with a commented-out `backend "azurerm"` block.
Provision a state storage account + container first (out-of-band) and
either:

1. Uncomment the block and supply values via `-backend-config` args at
   `terraform init`, **OR**
2. Leave the block commented and pass `-backend-config` flags from the
   workflows (already wired in all three workflows), **OR**
3. Switch to Terraform Cloud by uncommenting the `cloud {}` block and
   setting `TF_API_TOKEN`.

---

## ✅ Pre-deployment checklist

Before running your first `terraform apply`, make sure you have:

- [ ] Created the **target resource group** in Azure
      (e.g. `rg-storage-dev-aue`) — Terraform will NOT create it.
- [ ] Created the **state backend** (storage account + container) if
      you're using remote state.
- [ ] Created the **Log Analytics Workspace** (optional) and pasted its
      full resource ID into `log_analytics_workspace_id` in the
      relevant `.tfvars` file.
- [ ] For `sit` / `prod`: created a **user-assigned managed identity**
      with `get`, `wrap`, `unwrap` permissions on the Key Vault key,
      and pasted its resource ID into `user_assigned_identity_ids` and
      `customer_managed_key_identity_id`.
- [ ] Replaced the `TODO` placeholders in the `*.tfvars` files
      (resource group names, storage account base name, Key Vault key
      URI, UAMI IDs, allowed IP rules, allowed subnet IDs, Log
      Analytics workspace ID).
- [ ] Configured the four GitHub Environments (`dev`, `test`, `sit`,
      `prod`) with appropriate reviewers and wait timers.
- [ ] Added the required repository secrets (`AZURE_*`, optionally
      `TF_API_TOKEN`).
- [ ] Confirmed the resource group already exists in the target
      subscription — Terraform cannot create it for you from inside
      this module (separation of concerns: RG lifecycle is managed
      elsewhere).

---

## 🧪 First-time bootstrap (dev)

```bash
# 1. Clone and cd in
git clone <repo-url> && cd <repo>

# 2. Edit infrastructure/environments/dev.tfvars - set:
#    - resource_group_name (must already exist)
#    - storage_account_base_name (3-11 chars, lowercase alnum)
#    - tags

# 3. (One-time) create the state backend
az group create -n rg-tfstate-aue -l australiaeast
az storage account create -n sttfstateexample -g rg-tfstate-aue \
  -l australiaeast --sku Standard_LRS
az storage container create -n tfstate \
  --account-name sttfstateexample --auth-mode login

# 4. Trigger the plan workflow from the GitHub UI (Actions -> Terraform Plan -> Run workflow)
#    OR via CLI:
gh workflow run terraform-plan.yml -f environment=dev

# 5. Once plan looks good, trigger the apply workflow (manual approval in dev is optional):
gh workflow run terraform-apply.yml -f environment=dev
```

---

## 🩺 Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `Error: storage account name already exists` | Globally unique name collision | The `random_string` suffix should prevent this; rerun `terraform apply` |
| `Error: A different resource ... already exists` | Pre-existing storage account not in state | Use the import flow in `terraform-apply.yml` (set `import_address` + `import_id`) |
| `403 / Insufficient privileges` from Azure | Service principal missing `Storage Account Contributor` role | Grant the SP at the target resource group |
| `lifecycle.prevent_destroy` error on apply | Trying to destroy a protected resource | This is intentional. To destroy, edit `main.tf` and remove the lifecycle block, OR run the dedicated destroy runbook |
| PR comment says "truncated" | Plan output exceeded 60 KB | Download the full plan from the workflow run artifacts |
| `wait timer of 5 minutes` banner on `prod` | GitHub Environment protection rule | This is the required cooldown. Approve after the timer expires |

---

## 🛡️ Security notes

- Storage account names are exposed in state and outputs. They are not
  secrets, but treat the **account keys** (`primary_access_key`,
  `secondary_access_key`, `primary_connection_string`) as secrets — they
  are marked `sensitive = true` in `outputs.tf`.
- Consider rotating keys with the `azurerm_storage_account_customer_managed_key`
  / Key Vault rotation features rather than calling
  `az storage account keys regenerate` (which Terraform cannot detect).
- Prefer Azure AD authentication: set `default_to_oauth_authentication = true`
  and `shared_access_key_enabled = false` once all consumers are migrated.
- Network rules are **default-deny** in `sit` and `prod`. Make sure
  `allowed_ip_rules` and `allowed_subnet_ids` are populated before the
  first apply, or you will lock yourself out.

---

## 📜 License

Internal use only. See repository root for details.
