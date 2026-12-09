# G22 Owner Action Guide — Authenticated GitHub Actions

G22 remains BLOCKED until the repository owner verifies a GitHub Actions run for the intended V2.1.3.2.6 source and artifact.

1. On the trusted Windows development machine, install or update GitHub CLI (`gh`).
2. Run `gh auth login` and complete the browser/device flow. Do not paste tokens into ChatGPT, source files, or logs.
3. Confirm the repository with `gh repo view Clerans/NEXVISION-AI-ENGINEERING`.
4. Confirm the checked-out branch and commit with `git status --short`, `git rev-parse HEAD`, and `git log -1 --oneline`.
5. Inspect workflow runs for the exact target commit. Do not treat the historical V2.1.3.2.3 run as evidence for V2.1.3.2.6.
6. Download the artifact and verify the archive SHA-256 and embedded 241-file manifest.
7. Record run ID, URL, commit SHA, job conclusions, artifact name, artifact hash and verification output.

Only then may G22 be reconsidered for PASS.
