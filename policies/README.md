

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

## Supported controls

- **SC-28 (Protection of Information at Rest):** flags any GCS bucket without a customer-managed encryption key, and any S3 bucket without a matching encryption configuration.
- **AC-3 (Access Enforcement):** flags any GCS or S3 bucket that does not block all public access to the bucket. On GCP, it also flags firewall rules that open port 22 or 3389 to the internet.
- **CM-6 (Configuration Settings):** flags any resource that is missing one or more of the four required labels (GCP) or tags (AWS).

## The gate

`scripts/policy-gate.sh` runs the AWS policies against a saved Terraform plan and exits non-zero on any violation. This lab builds the gate mechanism and the trigger conditions: the gate fires on a broken plan and passes a compliant one.

The gate does not block a deployment yet. A non-compliant plan can still be applied, because nothing acts on the gate's exit code. The block comes when CI runs the gate on every pull request (Lab 4.3).

## How to run

Run the unit tests:

    opa test -v policies/

Run the gate against a workspace that has a saved `tfplan`:

    bash scripts/policy-gate.sh --workspace <path-to-terraform-folder>

`policy-gate: PASS` means the plan is compliant with all three controls. `policy-gate: FAIL` means at least one control failed; details are in `evidence/lab-3-4/conftest-results.json`.