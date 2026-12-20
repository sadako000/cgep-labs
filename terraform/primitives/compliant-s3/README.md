\# Compliant S3 Primitive



This Terraform module deploys an Amazon S3 bucket and a separate log bucket, with NIST SP 800-53 controls built in by default.



\*\*Enforced controls\*\*

1\. \*\*SC-28:\*\* AES-256 server-side encryption at rest

2\. \*\*AC-3:\*\* all four public access block settings enabled

3\. \*\*CM-6:\*\* versioning, plus four required compliance tags applied with provider `default\\\_tags`

4\. \*\*AU-3:\*\* server access logging to a separate, encrypted log bucket



\*\*Supported control\*\*

\- \*\*AU-6:\*\* access logs are stored in a separate bucket for review. The review process itself is outside this module.



\*\*Evidence\*\*

The deployed configuration is captured as JSON with `terraform show -json` and stored in `evidence/lab-2-3/` as machine-readable compliance evidence. The goal is evidence that comes directly from the system and that anyone can reproduce by running the same command, rather than screenshots, which can be cropped, edited, or go out of date.

