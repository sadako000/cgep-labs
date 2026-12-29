# Compliance policies (OPA / Rego)

These policies check a Terraform plan against NIST 800-53 controls before anything is built. Each rule turns a written control into code that a machine runs the same way every time, and each violation message names the resource, the control, and the fix.

The control IDs are cloud-portable, but the rules are not: a rule written for GCP resource types finds nothing in an AWS plan. So the library has a GCP rule and an AWS rule for each control, organized by control ID.

## Policies

| File | Cloud | Control | Severity | Remediation |
|---|---|---|---|---|
| `sc28_encryption.rego` | GCP | SC-28 | high | Add an `encryption { default_kms_key_name = ... }` block referencing a `google_kms_crypto_key` you control. |
| `sc28_encryption_aws.rego` | AWS | SC-28 | high | Add an `aws_s3_bucket_server_side_encryption_configuration` that references the bucket. |
| `ac3_no_public.rego` | GCP | AC-3 | critical | Set `uniform_bucket_level_access = true`, `public_access_prevention = "enforced"`. For firewalls, narrow `source_ranges` or remove the rule. |
| `ac3_no_public_aws.rego` | AWS | AC-3 | critical | Add an `aws_s3_bucket_public_access_block` for the bucket with all four flags set to `true`. |
| `cm6_required_tags.rego` | GCP | CM-6 | medium | Add the four required labels (`project`, `environment`, `managed_by`, `compliance_scope`) to the resource. |
| `cm6_required_tags_aws.rego` | AWS | CM-6 | medium | Add the missing tags (`Project`, `Environment`, `ManagedBy`, `ComplianceScope`) or use provider `default_tags`. |

## Enforced controls (AWS, at the merge into `main`)

- **SC-28 (Protection of Information at Rest):** flags any S3 bucket without a matching encryption configuration.
- **AC-3 (Access Enforcement):** flags any S3 bucket that does not block all public access to the bucket.
- **CM-6 (Configuration Settings):** flags any resource missing one or more of the four required tags.

These are enforced by the `grc-gate` workflow and a branch protection rule on `main` that requires the gate to pass, with no admin bypass.

## Supported controls (GCP)

The GCP versions of SC-28, AC-3 and CM-6 run by hand with `opa test` and `opa eval`. The CI gate does not run them yet.

## The gate

`.github/workflows/grc-gate.yml` runs on every pull request into `main`. It plans the Terraform, runs the three AWS policies with Conftest, and runs a tfsec scan that fails on high or critical findings. One tfsec check is excluded on purpose, with the reason recorded in `terraform/primitives/compliant-s3/.tfsec/config.yml`.

A failed check is a blocked merge, not a blocked commit. Bad code can still be committed and pushed to a branch, but it cannot be merged into `main` until a new commit fixes it. The bad commit and the fix both stay in the pull request history.

Every run, pass or fail, uploads an evidence artifact: `plan.json`, `plan.txt`, `conftest-results.json` and `tfsec.sarif`.

`scripts/policy-gate.sh` runs the same three AWS policies locally against a saved plan.

## What it can't do yet

- **Keep evidence past 90 days.** GitHub deletes the evidence artifact after 90 days. Long-term storage in the Object Lock evidence vault comes in Lab 4.4.
- **Stop a direct deploy to AWS.** The gate stops merges into `main` on GitHub. It cannot stop someone who runs `terraform apply` straight to AWS from a laptop. Running Conftest by hand first does not help here: someone trying to go around the gate would not run it.
- **Check other Terraform folders.** The gate only checks `terraform/primitives/compliant-s3`.

## How to run

Run the unit tests:

    opa test -v policies/

Run the gate locally against a workspace that has a saved `tfplan`:

    bash scripts/policy-gate.sh --workspace <path-to-terraform-folder>

In CI, the gate runs on its own when a pull request into `main` is opened or updated.