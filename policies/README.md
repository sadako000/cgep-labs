\# Compliance policies (OPA / Rego)



These policies check a Terraform plan against NIST 800-53 controls before anything is built. Each rule turns a written control into code that a machine runs the same way every time, and each violation message names the resource, the control, and the fix.



\## Policies



| File | Control | Severity | Remediation |

|---|---|---|---|

| `sc28\_encryption.rego` | SC-28 | high | Add an `encryption { default\_kms\_key\_name = ... }` block referencing a `google\_kms\_crypto\_key` you control. |

| `ac3\_no\_public.rego` | AC-3 | critical | Set `uniform\_bucket\_level\_access = true`, `public\_access\_prevention = "enforced"`. For firewalls, narrow `source\_ranges` or remove the rule. |

| `cm6\_required\_tags.rego` | CM-6 | medium | Add the four required labels (`project`, `environment`, `managed\_by`, `compliance\_scope`) to the resource. |



\## Supported controls



\- \*\*SC-28 (Protection of Information at Rest):\*\* flags any GCS bucket that has no customer-managed encryption key (CMEK).

\- \*\*AC-3 (Access Enforcement):\*\* flags any GCS bucket that is not locked down against public access, and any firewall rule that opens port 22 or 3389 to the internet.

\- \*\*CM-6 (Configuration Settings):\*\* flags any labelable resource that is missing one or more of the four required labels.



These policies report violations. They do not block a deployment yet; a CI gate is added in Lab 3.4.



\## How to run



Run the unit tests:



&#x20;   opa test -v policies/



Check a Terraform plan:



&#x20;   opa eval -d policies -i <path-to-plan.json> data.compliance.sc28.deny --format=pretty



An empty result (`\[]`) means the plan is compliant with that control.

