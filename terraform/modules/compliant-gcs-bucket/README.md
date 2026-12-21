\# Compliant GCS Bucket Module



This reusable Terraform module deploys a Google Cloud Storage bucket with its own customer-managed encryption key. The security controls are hardcoded in the module, every team that uses it gets the same baseline. The baseline cannot be disabled. 



\*\*Enforced controls\*\*

1\. \*\*SC-12:\*\* a customer-managed Cloud KMS key ring and key, owned by the project rather than by Google

2\. \*\*SC-13 / SC-28:\*\* the bucket is encrypted at rest with that key (CMEK), and the key rotates every 90 days

3\. \*\*AC-3:\*\* uniform bucket-level access and enforced public access prevention

4\. \*\*CM-6:\*\* versioning, plus four required compliance labels. Consumers can add labels, but cannot remove the required ones.



\*\*Supported control\*\*

\- \*\*AU-11:\*\* every bucket gets a retention policy, and production buckets must keep objects for at least 365 days, or `terraform plan` fails. The policy applies to any stored objects, not only audit records, and the retention lock is off, so it supports AU-11 rather than fully enforcing it.



\*\*How teams use it\*\*

A consumer sets only business settings: the environment, the retention period, and a bucket name suffix. The security settings are not exposed as inputs.



\*\*Evidence\*\*

Every deployment returns a `compliance\_attestation` output, a machine-readable record of the controls in effect. It is captured as JSON in `evidence/lab-2-4/attestation.json`, alongside the plan in `plan.json`.

