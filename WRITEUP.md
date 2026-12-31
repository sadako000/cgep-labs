\# Write-up



\## Lab 4.4: Evidence chain of custody



Every pull request into `main` runs the `grc-gate` workflow. The workflow bundles the run's evidence, signs it with Cosign keyless signing, and stores it in an S3 Object Lock vault. Anyone can check the chain later with `scripts/verify-evidence.sh <run\_id>`.



\### The four properties and what proves each one



| Property | What it means | What proves it | How it is checked |

|---|---|---|---|

| Authenticity | The evidence came from who it claims to | The `.sig.bundle`: Cosign's signature and Fulcio's short-lived certificate, tied to this repo's workflow through the GitHub OIDC token | `cosign verify-blob` (check 2 in `verify-evidence.sh`) |

| Integrity | The evidence has not changed since it was produced | The `.sha256` file (proves the data inside has not been changed), the signature (computed over the original bytes), and Object Lock (blocks overwriting the stored version) | Hash comparison (check 1) and `cosign verify-blob` (check 2) |

| Timeliness | There is a trustworthy record of when it was produced | The Rekor entry: Sigstore's public log records when the signature was made, independent of the pipeline's clock | `cosign verify-blob` confirms the Rekor entry exists (check 2) |

| Preservation | It is still there, protected, when someone comes looking | S3 Object Lock: it stops anyone from deleting the evidence and blocks overwriting the original file. `receipt.json` records exactly where it is (vault, key, version ID) | Retention date check (check 3) |



\### Proof from a real run



\- Run `52985866263`: `verify-evidence.sh` printed `Verified OK` and `CHAIN INTACT for run 52985866263`.

\- Receipt: `evidence/lab-4-4/receipt.json`.

\- Tamper test: a downloaded copy with one line added hashed to `828ed8bc...` instead of the original `420193ad...`, so the integrity check fails. Object Lock prevents writing the changed copy back over the original in the vault.



\### Limits



\- The vault uses GOVERNANCE mode with 1-day retention, for lab cleanup. In GOVERNANCE mode, a user with `s3:BypassGovernanceRetention` can still delete evidence, and evidence becomes deletable after 1 day. Production evidence would use COMPLIANCE mode with a retention period that matches the regulatory requirement.

\- The verify script accepts any workflow identity (`--certificate-identity-regexp '.\*'`). A stricter check would pin the exact workflow path for this repo.

