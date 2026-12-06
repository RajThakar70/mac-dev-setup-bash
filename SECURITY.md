# Security

Mac Dev Setup runs scripts with administrator rights, so security reports matter.

## Reporting a vulnerability
Please **don't** open a public issue. Use the repository's
[Security tab → Report a vulnerability](https://github.com/RajThakar70/mac-dev-setup-bash/security/advisories/new)
to report it privately. You'll get a reply within a week.

## Supported versions
Only the latest release gets fixes. The app updates itself, and `brew upgrade --cask mac-dev-setup` works too.

## How updates are protected
Every release zip is signed with an EdDSA key held only by the maintainer and the release workflow. The app refuses updates whose signature doesn't match the public key built into it. The app itself is ad-hoc signed and not notarized by Apple.
