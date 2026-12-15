# Privacy Policy

**Version 1.4, valid from 10 December 2026**

This policy explains which personal data we process in connection with Watchfall, our website and our shop, and what rights you have.

## 1. Who we are

**Kim Sjeltoft, trading as hikyard**, CVR 46942922, Sophienlund 118, 3400 Hillerød, Denmark, is the data controller for the processing described here. Contact: **contact@watchfall.com**.

## 2. The Watchfall software: we receive nothing

Watchfall runs on **your** servers. Everything you put into it, such as user accounts, e-mail addresses, hostnames, scan reports, settings and backups, stays on your servers. **We do not receive any of it.** Watchfall has no telemetry and no licence server.

- For personal data stored in your Watchfall installation, **you** (or your organisation) are the data controller. We do not process it on your behalf.
- **Optional outgoing requests:** the only optional outgoing requests are the update check, the vulnerability list update, hostname discovery and chat alerts. All are off until an administrator switches them on. Each request carries the Watchfall version number in its User-Agent header and the technical information that every web request carries, such as your server's IP address; apart from the chat alert messages described below, it contains nothing else about your Watchfall installation. The services below process the requests under their own privacy statements; we receive nothing. (When an administrator clicks Buy Pro, Renew Pro or Upgrade, the browser opens watchfall.com with the installation ID and Watchfall version filled in; see section 3. Watchfall itself sends nothing.)
  - **Update check:** if an administrator switches it on, Watchfall asks GitHub, Inc. for the newest Watchfall release once a day, shortly after each start, and when an administrator clicks "Check now".
  - **Vulnerability list update (Pro):** if an administrator switches it on, Watchfall downloads the newest list of known vulnerabilities from GitHub, Inc. once a day, shortly after each start, and when an administrator clicks "Update now".
  - **Hostname discovery (Pro):** if an administrator adds a root domain under Discovery and leaves "Public sources" on, Watchfall sends that domain name to the public certificate log search crt.sh (operated by Sectigo Limited) when the domain is added, once a day, and when an administrator clicks "Check now". Watchfall then looks up in DNS, through the DNS servers your server uses, the names it found, a short list of common names under the domain (such as www and mail), one random name to detect wildcard DNS, and any names an administrator pastes in. If an administrator connects the domain's DNS provider (currently Cloudflare, Inc.) with a read-only token, Watchfall also reads the domain's DNS records from that provider's API when the connection is made, once a day and on "Check now", under the administrator's own Cloudflare account. The token is stored encrypted in your installation and is not included in backups.
  - **Chat alerts (Pro):** if an administrator adds a channel under Settings → Chat notifications, Watchfall sends the alerts the administrator chose for it to the webhook address the administrator entered, at a chat service such as Discord, Slack or Microsoft Teams, or at any other address. A message can contain hostnames, grades, certificate expiry dates, vulnerability identifiers, the reason a scan failed, the name of a schedule and a link to your Watchfall. You choose that service and it processes the messages under your own agreement with it; we receive nothing. The webhook address is stored encrypted in your installation and is not included in backups.
- **Downloads:** when you download Watchfall from GitHub, GitHub processes your request under its own privacy statement. We do not receive download statistics that identify you.

## 3. Buying Pro

Pro is sold through **the merchant of record identified at checkout** (currently: Polar Software, Inc., USA). The merchant of record processes your payment details, billing address and VAT information as an independent controller under its own privacy policy. We never see your full payment details.

From the merchant of record we receive the order data we need: your name, company, e-mail address, country, VAT or other registration number (if given), the product (your plan, for example Pro 100) and price, any plan change (upgrade or downgrade), and the **installation ID** of your Watchfall, which the Buy Pro, Renew Pro and Upgrade buttons fill in automatically, so that we can issue your licence file. These buttons also send, when available, the **Watchfall version number** of your installation, so that the checkout can tell you when a plan needs a newer Watchfall version; we use it for nothing else.

- **Purpose:** to issue and renew your licence, handle refunds, send you notices about your licence and the Licence Terms, and provide support.
- **Legal basis:** if you personally are the customer, performance of our contract with you (GDPR Art. 6(1)(b)); if you are a contact person for a business or organisation, our legitimate interest in managing the customer relationship and the licence (Art. 6(1)(f)); and our legal duty to keep accounting records (Art. 6(1)(c), Danish Bookkeeping Act).
- **Storage period:** licence and customer-contact data is kept while the licence relationship is active and normally for up to 2 years afterwards, where needed for support, follow-up or dispute handling. Accounting material that we are legally required to keep is kept for 5 years from the end of the financial year to which it relates. We do not keep other data for 5 years only because some accounting records must be kept.

## 4. When you write to us

When you e-mail contact@watchfall.com, we process your e-mail address, name and the content of your message to answer you.

- **Legal basis:** our legitimate interest in answering enquiries (Art. 6(1)(f)), or the contract when you are personally the contracting customer (Art. 6(1)(b)).
- **Storage period:** as long as needed to handle your enquiry, and then normally up to 24 months after the last substantive contact, so that we can follow up on earlier conversations. We may keep specific correspondence longer where necessary for an ongoing dispute, a legal claim or a legal obligation.
- **Service providers:** incoming mail is received and forwarded by **Cloudflare, Inc.** (Email Routing), which acts as our data processor under its data processing terms. We read and answer the mail in a **Gmail** account. Google (Google Ireland Ltd. / Google LLC) provides that service under its own terms and privacy policy and is responsible for its own processing of the messages.

## 5. Our website (watchfall.com)

Our website uses **no cookies, no tracking and no analytics**. When you visit it, our network provider Cloudflare, Inc. processes technical data such as your IP address, the page requested, the time and your browser type, to deliver and protect the site. For data processed on our behalf in providing these network and security services, Cloudflare acts as our processor under its data processing terms. Cloudflare may separately process limited account, security or legal-compliance data for its own purposes under its own privacy terms.

- **Legal basis:** our legitimate interest in a secure, working website (Art. 6(1)(f)).
- **Storage period:** our web server keeps no access logs. Rare technical error messages, which may contain an IP address, are kept for no more than 30 days and are also size-limited, unless a specific record must be kept longer to investigate or document a security incident.

## 6. Transfers outside the EU/EEA

Some service providers above may process personal data outside the EU/EEA, including in the United States. Where the relevant US recipient participates in the EU–US Data Privacy Framework, the transfer may rely on the European Commission's adequacy decision. Otherwise, we use an applicable transfer mechanism such as the European Commission's standard contractual clauses, together with any supplementary safeguards required for the transfer. The mechanism used depends on the provider and may change if providers or certifications change. You may contact us to obtain further information about the safeguards applicable to international transfers, including a copy of the relevant safeguards where applicable.

## 7. Your rights

Depending on the circumstances and the conditions in the GDPR, you have the right to access your personal data, to have it corrected or deleted, to restrict its processing, to object to processing based on our legitimate interest, and to receive your data in a portable format. Write to contact@watchfall.com.

You can also complain to the Danish Data Protection Agency (Datatilsynet), Carl Jacobsens Vej 35, 2500 Valby, Denmark, www.datatilsynet.dk.

We do not use automated decision-making or profiling.

## 8. Changes

We may update this policy, for example when we add or replace services. The current version is always published in the Watchfall repository on GitHub and on watchfall.com.
