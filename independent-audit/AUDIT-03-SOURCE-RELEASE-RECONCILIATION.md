# Source / Manifest / Release Reconciliation — V2.1.3.2.6

## Result

The frozen release archive and the reconciled audit workspace both match the 241-entry manifest. The originally uploaded workspace had one mismatch, `verify-setup.ps1`. The audit copy restores the frozen archive version and preserves the differing workspace variant separately.

| Layer | Result |
|---|---|
| Frozen archive SHA-256 | `e2403abf63571d4c9a7da3076c8a668018e133abfc1d3c981618eca5de45c6f4` |
| Embedded manifest | 241/241 matched |
| Reconciled workspace manifest | 241/241 matched |
| Missing manifest files | 0 |
| Workspace mismatches after reconciliation | 0 |
| ZIP duplicate entries | 0 |
| ZIP backslash entries | 0 |
| ZIP traversal entries | 0 |

## Release preservation

The existing V2.1.3.2.6 archive was not rebuilt or overwritten. No V2.1.3.2.7 release was created. The audit package is a separate review copy and must not be mistaken for an official release artifact.

## Remaining uncertainty

The exact historical cause of the workspace mismatch remains NOT VERIFIED without Git metadata.
