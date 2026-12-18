# Candidate inventory

SHA256SUMS.txt lists source files using lowercase SHA-256, two spaces and a relative path with forward slashes. Its own digest is covered by the detached ZIP checksum. Preserve exact bytes. The offline check excludes only root .git, logs and dist. Packaging copies listed files and the manifest into a clean temporary directory and compares the staged digests.

The release includes 15 PowerShell scripts and the full 63-file project template. Operational logs and Git history stay outside the ZIP. Rebuild the manifest after intentional source changes and review its diff before committing. Historical certification fixtures use their own synthetic metadata in temporary folders.
