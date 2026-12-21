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

## Transactional email service

No mail server of your own? Any transactional email service with an SMTP relay works, for example Amazon SES, Mailgun, Postmark or SendGrid. Prefer the EU region of the service, or an EU-based service such as Scaleway Transactional Email, when you send mail to students in the EU.

1. Add your domain at the service and publish the DNS records it shows. Keep a single SPF record: add the service's `include:` to your existing one.
2. Create SMTP credentials.
3. In VMStack → Email Settings, fill in the service's SMTP host, port `587`, the SMTP user and password, and always a **From address** on your verified domain, e.g. `VMStack <noreply@yourschool.be>`. The SMTP login of these services is not a valid sender.

Turn off **click and open tracking** at the service. Click tracking rewrites the links in confirmation and password-reset mails, which makes them look like phishing and can break them. Avoid services that add an unsubscribe link to transactional mail: a user who clicks it no longer receives password resets.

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

Microsoft is also turning off SMTP login with a password (basic authentication): from the end of December 2026 it is disabled by default in every tenant (an admin can still turn it back on), and Microsoft will announce a final removal date in the second half of 2027. Options:

1. **Ask your Microsoft 365 admin** to allow SMTP AUTH for that one mailbox only (Exchange admin center → the mailbox → Email apps → *Authenticated SMTP*). This is a temporary fix: Microsoft plans to remove password-based SMTP login.
2. **Use an SMTP relay**: your school's own mail relay, or a transactional email service (see above) with your own domain and SPF/DKIM records.

Sign-in with Microsoft (OAuth), which works without SMTP passwords, is planned for VMStack 1.4.

## Delivery tips

- Send from an address on your own domain, and make sure SPF and DKIM are set for it; otherwise confirmation mails often end up in spam or quarantine.
- Gmail does not show a mail in your inbox when sender and recipient are the same account; it is in *Sent*.
