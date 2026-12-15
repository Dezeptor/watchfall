# Watchfall Licence Terms (EULA)

**Version 1.1, valid from 10 December 2026**

These terms apply between **Kim Sjeltoft, trading as hikyard**, CVR 46942922, Sophienlund 118, 3400 Hillerød, Denmark ("we", "us") and the person or organisation that installs or uses Watchfall ("you"). You accept these terms when you buy a Pro licence (you confirm them at checkout) and when you create the first administrator account in Watchfall. In any case, by installing or using Watchfall you accept these terms. If you accept them on behalf of an organisation, you confirm that you may bind it.

## 1. What Watchfall is

Watchfall is self-hosted software for checking the TLS/SSL configuration and certificates of servers. It runs on your own servers. It is offered in two editions:

- **Free edition:** free of charge, for any lawful use, with the limits shown in the software (currently 5 hostnames, 5 certificate monitors, 1 administrator and 1 user, 1 scan at a time).
- **Pro edition:** unlocked with a paid licence file for one installation, in a plan that sets how many hostnames it covers (section 3).

We may change the features and limits of either edition in new versions. A version you have already installed keeps working as it is.

## 2. Your licence to use Watchfall

We grant you a non-exclusive, non-transferable right to install and use Watchfall on servers you control, for your own internal purposes and those of your organisation, in line with these terms.

You may not:

- sell, rent, lend or redistribute Watchfall, or offer it as a hosted service to third parties, unless we agree in writing;
- change, remove or get around the licence check, the edition limits, the hostname limit of your plan or copyright notices;
- distribute modified versions of Watchfall's own software or of the complete Watchfall images, except where the licences of the third-party components contained in them allow you to copy, modify or redistribute those components;
- decompile or reverse engineer Watchfall, except where the law expressly allows this and cannot be excluded by contract.

Watchfall's program code can be read inside the images. Reading it, for example to check what Watchfall does on your servers, is allowed and is not reverse engineering under these terms. What these terms forbid is getting around the licence check or the edition limits, and copying the code into other software or redistributing it, changed or not, except to the extent that mandatory law permits the relevant act and that permission cannot be excluded by contract.

Watchfall contains third-party software under its own licences, among them testssl.sh (GPL-2.0), Alpine Linux packages and Node.js. Those licences apply to those components, and nothing in these terms limits your rights under them. See the [list of third-party licences](https://github.com/Dezeptor/watchfall/blob/main/docs/third-party-licences.md) and the [written offer for the GPL source code](https://github.com/Dezeptor/watchfall/blob/main/docs/gpl-source-offer.md).

## 3. Pro licence

- **Business customers only.** Pro is sold only to businesses, organisations and public bodies, not to consumers. By buying Pro you confirm that you buy it for your business or profession. If we reasonably determine that a Pro purchase was made by a consumer, we may cancel the Pro licence and arrange a refund through the merchant of record rather than rely on the business-only provisions against that consumer.
- **One installation.** A Pro licence is issued for one Watchfall installation, identified by its installation ID. It may not be used on other installations. If you move Watchfall to a new server with its backup and restore function, the licence moves with it; the old installation must then no longer be used.
- **Plans.** Pro is sold in plans that differ only in the number of hostnames they cover and in their price, currently Pro 25, Pro 100, Pro 250 and Pro Unlimited. Your plan is shown at checkout and under Settings → Licence.
- **How hostnames are counted.** Each different hostname counts once, however often it is scanned. It counts as long as Watchfall has saved results for it (including failed or cancelled scans) or a scan of it is running or waiting. When all its saved results are deleted, its place is free again. Certificate monitors do not count towards the plan.
- **At the limit.** When your plan's limit is reached, the hostnames you already have can still be scanned, but Watchfall does not add new ones. If you have more hostnames than your plan covers, for example after a downgrade or after restoring a backup, you can keep scanning those you have, but you cannot add new ones until you are below the limit.
- **Recent version needed.** Plans with a hostname limit need a recent version of Watchfall. The checkout tells you if yours must be updated first. An older version does not accept a licence file for such a plan, so update Watchfall before you install it.
- **Upgrades.** You can move to a larger plan at any time. You pay only the price difference for the rest of the current licence year, charged when you upgrade, and you receive a new licence file for the larger plan with the same expiry date. From your next renewal you pay the price of the larger plan.
- **Downgrades.** You can move to a smaller plan. The change takes effect at your next renewal, when you receive a licence file for the smaller plan. Until then your current plan stays in force; nothing is refunded or credited for the current licence year.
- **Newest licence file only.** When you receive a new licence file for your installation, for example after an upgrade, a downgrade, a renewal or a refund of an upgrade, only that newest file may be used; earlier licence files for the same installation must no longer be used.
- **Licences issued before 10 December 2026.** A Pro licence issued before 10 December 2026, when the plans were introduced, has no hostname limit until it ends (including its grace period). Unless you choose another plan, it renews as Pro 25 at the price you paid for your current licence year (subject to "Prices" below). We will tell you by e-mail at least 30 days before that renewal, and you can choose another plan or cancel before it. The renewed licence file needs a recent version of Watchfall (see above).
- **Term and renewal.** A Pro licence runs for one year. It renews automatically for one more year at a time unless you cancel it before the renewal date. You can cancel at any time, using the cancellation method provided by the merchant of record or by writing to us, with effect from the end of the current year.
- **Offline check.** The licence is checked offline inside your installation. Watchfall never sends us data to check it (section 7).
- **When a licence ends.** After the expiry date Pro stays active for a grace period of 14 days. After that Watchfall continues as the Free edition. **Nothing is deleted:** your data, reports and settings stay in place, and Pro features become available again when you add a new licence.
- **Prices.** Prices are shown on watchfall.com and at checkout. We will tell you about a price change at least 30 days before it applies to your next renewal.

## 4. Purchase, payment and refunds

- **Who sells and who licenses.** You buy Pro licences from **the merchant of record identified at checkout**, which acts as reseller for the purchase. The merchant of record processes the payment, issues the invoice and collects and pays the applicable VAT and sales taxes. Its own buyer terms apply to the purchase. **Watchfall itself is licensed to you by Kim Sjeltoft, trading as hikyard, under these Licence Terms.**
- **14-day refund.** We offer a full refund if you request one within 14 days after an initial purchase or a renewal, without giving a reason. Use the refund or contact method provided by the merchant of record, or write to contact@watchfall.com. We arrange the refund through the merchant of record; refunds remain subject to the merchant of record's fraud, abuse and payment-processing controls. The licence ends when the refund is completed, without the grace period. The same 14 days apply to the amount paid for an upgrade: if you request a refund of it, your previous plan applies again and we send you a new licence file for that plan, which you must then use.
- **Licence files after a refund or termination.** Upon termination of your Pro licence following a refund or termination for breach, your right to use the Pro features ends immediately. As licence verification takes place offline, you are responsible for removing the licence file and ceasing use of the Pro features.

## 5. Updates and support

- Updates are published as new versions. We decide what they contain. Installing them is your decision.
- Pro includes support by e-mail at **contact@watchfall.com** on a best-effort basis. We aim to answer within 2 business days but do not guarantee response or fix times.
- The Free edition comes without support.
- Nothing in this section limits our obligations to provide security updates, address vulnerabilities or otherwise comply with mandatory product cybersecurity requirements under applicable law.

## 6. Your responsibilities

- **Only scan what you may scan.** Use Watchfall only on servers and addresses you own or have permission to test. Scanning third-party systems without permission may be illegal. You must comply with applicable law and must not use Watchfall to disrupt, damage or overload systems or networks, or to gain unauthorised access to them. You must not use Watchfall findings to exploit a system that you are not authorised to test. You are responsible for every scan started from your installation.
- You are responsible for running, securing and backing up your installation and its data, including keeping your backup passphrase safe.
- You are responsible for the personal data you store in Watchfall, such as user accounts and e-mail addresses. For that data you are the data controller (see our [privacy policy](https://github.com/Dezeptor/watchfall/blob/main/PRIVACY.md)).

## 7. No data to us

Watchfall does not send us any data. It has no telemetry and no licence server. The only optional outgoing requests are the update check and the vulnerability list update. Both are off by default and both go to GitHub, Inc. If an administrator switches on the update check, Watchfall asks GitHub for the newest Watchfall release once a day, shortly after each start, and when an administrator clicks "Check now". If an administrator switches on the vulnerability list update (Pro), Watchfall downloads the newest list of known vulnerabilities from GitHub once a day, shortly after each start, and when an administrator clicks "Update now". Each request carries the Watchfall version number in its User-Agent header and the technical information that every web request carries, such as your server's IP address. It contains nothing else about your Watchfall installation. We do not receive these requests or any data from them. The Pro features hostname discovery and chat alerts also make outgoing requests once an administrator sets them up; the privacy policy describes them, and they do not go to us either. When an administrator clicks Buy Pro, Renew Pro or Upgrade, the browser opens watchfall.com with your installation ID and Watchfall version filled in (privacy policy, section 3); Watchfall itself sends nothing.

## 8. Warranty

Watchfall is provided as it is. It reports findings from automated checks; it cannot find every weakness and does not guarantee that your systems are secure or that certificates will not expire. Results can be incomplete or wrong, for example when a server cannot be reached. Vulnerability information is a screening aid only. A finding that software is "possibly affected" is based on the version reported by the scanned server and on third-party vulnerability data, including NVD and CISA KEV. It can contain false positives or false negatives, can be incomplete or outdated, and does not establish whether a vulnerability is actually exploitable in your environment. You should not rely on Watchfall as your only security measure. To the extent the law allows, we give no warranty beyond what these terms state.

## 9. Liability

- **To the maximum extent permitted by applicable law**, our total liability under these terms is limited to the amount paid for your Pro licence, including upgrades, in the 12 months before the event that caused the claim. The Free edition is provided free of charge, and for it our liability is limited to zero.
- **To the same extent**, we are not liable for indirect or consequential loss, such as lost profit, lost data, business interruption or loss of goodwill.
- These limits do not apply where liability cannot be limited by law, in particular for intent or gross negligence.
- Nothing in these terms excludes or limits liability or rights that cannot lawfully be excluded or limited, including mandatory rights of consumers.

## 10. Ending these terms

You can stop using Watchfall at any time. If you seriously breach these terms (for example by getting around the licence check), we may end your licence by written notice. Termination for breach gives you no right to a refund from us; any refund that the merchant of record grants independently is governed by its own terms. Sections 6, 8, 9 and 12 continue after the end.

## 11. Changes to these terms

We may update these terms. New terms apply to new versions of Watchfall and, for Pro, from your next renewal. We will publish them in this repository and on watchfall.com and, for Pro customers, tell you by e-mail at least 30 days before they apply to you. If you install a new version that requires acceptance of updated terms, those updated terms apply to that version once you expressly accept them; however, a material change to the terms of an already-paid Pro period will not apply to that existing period unless you expressly agree to the earlier change.

## 12. Law and courts

These terms are governed by Danish law. The United Nations Convention on Contracts for the International Sale of Goods (CISG) does not apply. Disputes are subject to the exclusive jurisdiction of the Danish courts, with the District Court of Hillerød (Retten i Hillerød) as the agreed court of first instance, to the extent permitted by applicable law. Nothing in this section deprives consumers of mandatory legal protections or jurisdictional rights available to them under applicable law.

## Contact

Kim Sjeltoft, trading as hikyard, CVR 46942922, Sophienlund 118, 3400 Hillerød, Denmark · contact@watchfall.com · https://watchfall.com

Copyright © 2026 Kim Sjeltoft / hikyard. All rights reserved in Watchfall's own software and materials. Third-party components remain under their own licences.
