# Email

VMStack sends email for account confirmation, teacher notifications and password resets. Configure it in the admin dashboard → **Email Settings**, then use **Send Test**.

Any SMTP server with STARTTLS on port 587 works.

## Gmail / Google Workspace

| Field | Value |
|---|---|
| SMTP host | `smtp.gmail.com` |
| Port | `587` |
| User | the full mailbox address |
| Password | an **app password** (Google account → Security → 2-Step Verification → App passwords), not your normal password |

## Brevo (SMTP relay, free up to 300 mails a day)

1. Create a Brevo account and add your domain under *Senders, Domains & Dedicated IPs → Domains*. Add the DNS records Brevo shows (keep a single SPF record: add Brevo's `include:` to your existing one).
2. Add a sender, e.g. `noreply@yourschool.be`.
3. Create an SMTP key under *SMTP & API → SMTP*.
4. In VMStack → Email Settings:

| Field | Value |
|---|---|
| SMTP host | `smtp-relay.brevo.com` |
| Port | `587` |
| User | your Brevo SMTP login (`…@smtp-brevo.com`) |
| Password | the SMTP key |
| From address | `VMStack <noreply@yourschool.be>` — must be a sender or domain verified in Brevo |

Mailgun and Amazon SES work the same way: always fill in **From address**, because their SMTP login is not a valid sender.

## Microsoft 365

| Field | Value |
|---|---|
| SMTP host | `smtp.office365.com` |
| Port | `587` |
| User | a dedicated mailbox, e.g. `vmstack@yourschool.be` |

Many Microsoft 365 tenants block SMTP login. You then see:

```
535 5.7.139 Authentication unsuccessful, SmtpClientAuthentication is disabled for the Tenant
```

Microsoft is also turning off SMTP login with a password (basic authentication) by default. Options:

1. **Ask your Microsoft 365 admin** to allow SMTP AUTH for that one mailbox only (Exchange admin center → the mailbox → Email apps → *Authenticated SMTP*). This is a temporary fix: Microsoft plans to remove password-based SMTP login.
2. **Use an SMTP relay**: your school's own mail relay, or a transactional email service (for example Brevo, Mailgun or Amazon SES) with your own domain and SPF/DKIM records.

<!-- TODO: Microsoft Graph sendMail support is on the roadmap -->

## Delivery tips

- Send from an address on your own domain, and make sure SPF and DKIM are set for it; otherwise confirmation mails often end up in spam or quarantine.
- Gmail does not show a mail in your inbox when sender and recipient are the same account; it is in *Sent*.
