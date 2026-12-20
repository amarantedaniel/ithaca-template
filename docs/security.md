# Privacy and security

- Keep personal files, cookies, keys, credentials and pairing URLs out of this repository. Store private work outside the checkout. Review staged files before every push.
- Give each user a separate standard macOS account. Keep the workspace private. Administrators can still gain access and other processes under the same account share its permissions.
- Chrome integration can act on authenticated pages. Use a dedicated profile with only the sites you need. Keep site permissions narrow. Treat the assistant instructions as guidance. They cannot enforce a security boundary or prevent prompt injection.
- Review financial actions, sensitive uploads and messages personally. Never grant blanket approvals or ask an assistant to enter passwords, MFA codes or recovery secrets.
- Remote Control sends data through Anthropic. Review the vendor’s data policies and account settings before working with private material. The supplied agents discard their console output to reduce the risk of logging session URLs. Apps can still maintain their own history.
- Keep the OS, Chrome, extension, CLI and remote clients patched. Retire machines that no longer receive important security updates. Never expose SSH or Screen Sharing directly to the internet.
- A VPN only controls its own network path. To restrict incoming Tailscale connections on a client, review [Shields Up](https://tailscale.com/docs/features/client/manage-preferences). Check Wi-Fi and IPv6 access separately.
- If a session is compromised, stop its login jobs, disconnect affected accounts and revoke access from a trusted device. Check external activity before restoring service. Never post private diagnostics in a public issue.
