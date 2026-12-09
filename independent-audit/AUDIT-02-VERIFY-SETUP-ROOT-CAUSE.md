# `verify-setup.ps1` Root-Cause Investigation — V2.1.3.2.6

## Compared versions

| Source | SHA-256 | Finding |
|---|---|---|
| Frozen archive / manifest | `1372cb72eab80ca6c3d7f9c5089043c5314be591ff2c14505ac8419b013b86fe` | Matches frozen release manifest |
| Uploaded workspace variant | `1c62aaf78130c3523fa3e0a8a8efa4d619a3d18492e524c9dacc332dbaa7095b` | Does not match frozen manifest |

## Technical difference

The workspace variant reformats PowerShell control-flow blocks and changes six optional MCP server checks from explicit `PSObject.Properties` existence checks to direct property access. The frozen version uses explicit existence checks, which are safer when optional configuration entries are absent under strict mode.

## Authority decision

For the already-frozen V2.1.3.2.6 artifact, the archive version is authoritative: it matches the embedded release payload and the manifest. The audit copy restores that version at the project root and preserves the workspace variant as `evidence/verify-setup.workspace-variant.ps1`.

## Historical cause

**NOT DETERMINED.** The upload contains no `.git` metadata. It is therefore impossible to establish whether the workspace version was an accidental edit, an intentional post-freeze fix, a formatting operation, or a later restoration. No claim about commit history is made.

## Owner action

Provide a Git clone or `git bundle` containing the relevant history if the exact origin and commit of the change must be established. Do not merge the workspace variant into V2.1.3.2.6 without that review.
