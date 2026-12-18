# Verification record · 2.1.3.2.6-rc1

The offline source check validates the manifest, dependency catalog version, template counts, JSON syntax, status labels and selected proxy behavior without contacting live servers. Run it with node scripts/check-candidate.js. For the archive, compare its SHA-256 with the detached checksum before extraction.

Windows installation, the two PowerShell suites, new CI jobs and live MCP sessions remain unverified for this build. Previous test logs are excluded. The Windows workflow captures new evidence separately from the ZIP. Test-DocumentConsistency.ps1 validates historical certification records using the fixtures in ConsistencyValidator.Tests.ps1. Use the candidate checker for this source distribution.
