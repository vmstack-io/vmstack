# Security policy

Thank you for helping keep VMStack and its users safe.

## Supported versions

Security fixes are released for the **latest version** of VMStack. Please update to the latest release before reporting an issue.

## Reporting a vulnerability

**Please do not report security issues in public GitHub issues or discussions.**

Report them privately instead:

- **Preferred:** [Report a vulnerability](https://github.com/vmstack-io/vmstack/security/advisories/new) through GitHub's private vulnerability reporting
- **Or by email:** hello@vmstack.io, with the subject `SECURITY`

Please include:

- the VMStack version and your Proxmox VE version
- a description of the issue and its impact
- steps to reproduce, or a proof of concept

## What you can expect

- An acknowledgement of your report within **3 working days**
- An assessment and, where needed, a fix plan within **10 working days**
- Coordinated disclosure: we ask you to give us up to **90 days** to release a fix before you publish details
- Credit in the release notes, if you wish

## Scope

In scope: the VMStack portal and container image published at `ghcr.io/vmstack-io/vmstack`.

Out of scope:

- vulnerabilities in Proxmox VE itself (report those to [Proxmox](https://www.proxmox.com/en/security))
- issues that require an already compromised host or admin account
- denial-of-service tests against systems you do not own
- social engineering

## Good faith

We will not take legal action against anyone who reports a vulnerability in good faith, stays within this policy, and does not access, modify or destroy data that is not theirs.

VMStack is developed by BlueSense, Aalst, Belgium.
