# Accounting connectors: decision record

Status: draft for owner decision. Part of issue #62 (deliverable 1). No connector is implemented by this document.

Sources checked: 2026-12-12.

## How the sources were gathered (read this first)

- Every row below carries a URL. Each URL was returned by a web search run on 2026-12-12 and the facts come from the search result text for that URL.
- Direct page fetches were blocked in the research environment (vendor hosts did not resolve), so no vendor page was loaded in full. Facts are therefore "search-surfaced", not "page-read". A reviewer should open the key links before the owner relies on them, especially the ones marked "confirm".
- "not verified" means no source was found. It does not mean the answer is no.
- Prices are deliberately not quoted. Vendors change them often and several pages disagree. Each row gives the licence model only.
- Vendor claims are vendor claims. The issue notes that no independent Québec market-share data exists, so this record does not rank products by popularity.

## Scope and rules this record follows

- Read-only access and drafts only. No posting to a ledger, ever, from this feature.
- Any connector that sends data out of the device passes the approval gate: a person approves it before it is sent.
- GST/QST CSV is the universal fallback (see below).
- Desktop control of a scoped local machine is the accepted workaround for Québec API limits (issue #62 scope).

## Summary

| Product | Real API? | Auth model | Québec developer can join programme? | Read-only possible? | Licence / cost model |
|---|---|---|---|---|---|
| QuickBooks Online | Yes (REST) | OAuth 2.0 | Not verified for a Québec developer; Intuit's App Partner Program expansion to Canada excludes Québec (Nov 2025) | Only by app discipline: the accounting scope is not read-only | Program tiers with a free Builder tier; metered above that |
| Acomba desktop | ODBC module and SDK | ODBC connection; SDK key via Acomba developer programme | Yes, a paid developer programme exists (Québec vendor) | ODBC module is read/write; read-only must be enforced by the connector | Customer buys ODBC add-on; developer programme is paid |
| Acomba GO (ACCEO Connect) | No public API found | Identification key issued by Acomba, integration on request | Yes, via developer programme (Partner tiers), on request | Not verified | SaaS monthly plans; developer programme paid |
| Avantage | No public API found | Not verified | Not verified | Not verified | Not verified |
| Simple Comptable / Sage 50 Canada | No web API; SDK and ODBC | SDK (key/partner), ODBC, file export | Sources conflict: free SDK via partner hub vs. paid developer programme | ODBC read; CSV export | Desktop licence; SDK terms conflict |
| Xero | Yes (REST) | OAuth 2.0, granular `.read` scopes | Not verified for Canada specifically | Yes, via `.read` scopes | Developer tiers by connections and data volume since 2026-03-02 |
| Wave | Yes (GraphQL) | OAuth 2.0 (or full-access token for own use) | Developer portal exists; Canada eligibility for apps not verified | Not verified (scopes not confirmed) | Wave plan of the business must be Pro or Advisor for third-party access |
| Zoho Books | Yes (REST v3/v4) | OAuth 2.0, per-operation scopes incl. READ | Not verified | Yes, `.READ` scopes exist | API access in a paid plan; Canadian data centre |
| Odoo | Yes (JSON-2, v19+) | API key as bearer token | Not applicable (open API) | By user access rights of the key's owner | JSON-2 API only on Custom plans (Odoo Online) |

## Per product

### QuickBooks Online (Intuit)

- Export format: reports export to Excel/CSV or PDF; Québec shows a GST/QST Detail report. [Intuit help, sales tax reports](https://quickbooks.intuit.com/learn-support/en-ca/help-article/sales-taxes/use-reports-troubleshoot-problems-sales-tax/L3EOU7upE_CA_en_CA); [community answer on exporting GST reports](https://quickbooks.intuit.com/community/gst-94/how-to-export-gst-report-for-last-quarter-181087). A community post (not Intuit) says a combined GST+QST export may not split the two taxes ([request thread](https://dext.uservoice.com/forums/934215-prepare/suggestions/45894187-show-each-tax-in-csv-download-not-combined)). Confirm in a real Canadian file.
- API and auth: REST API, OAuth 2.0, scope `com.intuit.quickbooks.accounting` ([Intuit scopes](https://developer.intuit.com/app/developer/qbo/docs/learn/scopes)). The search results did not show a read-only variant of that scope, so read-only is enforced by our connector code (confirm with Intuit docs).
- Québec programme constraint: Intuit's developer blog states that from 2025-11-03 the Intuit App Partner Program expands to the UK, Australia and Canada, excluding Québec ([Intuit blog](https://blogs.a.intuit.com/?p=35224)). The [Intuit App Partner Program FAQ](https://developer.intuit.com/app/developer/qbo/docs/get-started/partner-faq) confirms the date and the exclusion in the version seen at that time, and says all apps are automatically enrolled at the Builder tier. A later FAQ version (header dated 2026-07-24 in the search result) did not repeat the Canada sentence, so the current status is not verified. No source explains the reason for the exclusion. What this means for a Québec developer in practice (can an app still be built and published) is not verified.
- Québec product fit: QBO Canada supports QST and a French interface per Intuit marketing; community posts report French labels for TPS/TVQ are inconsistent ([Intuit comparison page](https://quickbooks.intuit.com/ca/resources/running-a-business/quickbooks-canada-vs-quickbooks-us/); [community thread](https://quickbooks.intuit.com/learn-support/en-ca/taxes/how-do-you-display-sales-taxes-with-french-acronyms/00/717620)). Québec returns are filed with Revenu Québec, not through QBO ([Intuit filing guide](https://quickbooks.intuit.com/learn-support/en-ca/taxes/file-sales-tax/00/261654)).
- Cost: the FAQ says Builder-tier apps pay no platform fee and are capped at 500,000 CorePlus API calls a month; higher tiers pay a flat monthly fee plus variable fees ([FAQ](https://developer.intuit.com/app/developer/qbo/docs/get-started/partner-faq)). Customers pay their own QBO subscription.

### Acomba (desktop)

- API/auth: "ODBC for Acomba" gives read/write access to most Acomba data tables and, per Acomba, lets you build Acomba-compatible solutions without the SDK ([Acomba ODBC module](https://www.acomba.com/en/additional-modules/odbc-for-acomba/)). It connects through DAO/ADO over ODBC. Because the module is read/write, "read-only" cannot be assumed from the product; the connector must issue SELECT only and, where possible, use a restricted Acomba user (confirm).
- Programme: Acomba runs a developer programme with tiers; a higher tier adds SDK access, and the first step is to contact Acomba for an identification key ([Acomba developers programme](https://www.acomba.com/en/partners/developers/)). Acomba is a Québec vendor (ACCEO Solutions PME, Québec City) ([ACCEO, Acomba](https://www.acceo.com/en/products/acomba/)). Whether a Québec business is eligible is not stated as a restriction; none was found.
- Export format: CSV export from Acomba desktop is not verified. The separate "Report Generator for Excel" add-on draws Acomba data into Excel ([Acomba add-on](https://www.acomba.com/en/additional-modules/report-generator-for-excel/)).
- Cost: desktop licence plus the ODBC add-on (monthly listing); the developer programme is an annual fee. See the linked pages; prices not quoted.

### Acomba GO (ACCEO Connect)

- API/auth: no public API reference was found. Acomba's developer programme lists integration with Acomba GO via ACCEO Connect "on request", and says the first step is to contact customer service for an identification key ([Acomba developers programme](https://www.acomba.com/en/partners/developers/)). A third-party unified-API vendor lists an Acomba GO connector as beta ([Unified.to listing](https://unified.to/integrations/acombago)); that is vendor marketing, not Acomba documentation.
- Export: Acomba's pages mention export only for specific features (inventory adjustment reports, budget tracking), not general CSV ([Acomba GO Ultimate](https://www.acomba.com/en/solutions/acomba-go/ultimate/)). General CSV export is not verified.
- Cost: SaaS monthly plans by tier, extra users priced per month ([Acomba GO plans](https://www.acomba.com/en/solutions/acomba-go/how-much-does-acomba-go-cost)); Acomba's own pages disagree on some figures, so none are quoted.

### Avantage (ACCEO)

- Product: accounting and management software for SMBs, vendor says used by more than 10,000 SMBs, strong in construction ([ACCEO, Avantage](https://www.acceo.com/en/?p=816); [TrustRadius](https://www.trustradius.com/compare-products/acceo-avantage-smb)). Listed by Revenu Québec among software authorised for RL slips ([Revenu Québec](https://www.revenuquebec.ca/fr/partenaires/produits-autorises/logiciels-autorises/releves/)).
- API: no public API reference or developer portal found. A third-party help article shows an integration that installs a sync agent on a local-disk Avantage install, needs the Avantage user and company number, and does not support network/NAS installs or the cloud version ([third-party guide](https://intercom.help/progression-f824412ad89e/fr/articles/13621287-integration-comptable-avantage)). That is one partner's design, not a general API.
- Acomba's programme mentions "SDK Avantage" at its higher tier ([Acomba developers programme](https://www.acomba.com/en/partners/developers/)); terms for it are not verified.
- Export format, read-only access and cost: not verified.

### Simple Comptable / Sage 50 Canada

- Naming: no source was found for the product name "Simple Comptable"; the French-Canadian Sage 50 pages are at [Sage 50 (fr-CA)](https://www.sage.com/fr-ca/produits/sage-50/desktop/). Treat "Simple Comptable" as not verified and confirm what the owner means.
- Export: Sage 50 exports CSV for some record types (for example chart of accounts) but not historical general-ledger transactions ([Sage community, export/import](https://communityhub.sage.com/ca/sage_50/b/sage_50_comptabilite_fr_blog/posts/comprendre-l-exportation-et-l-importation-dans-sage-50-canada)). Form-data export creates CSV when printing or emailing forms ([Sage community](https://communityhub.sage.com/ca/sage_50/f/accounts-payable-receivable-modules/167396/form-data-export-to-csv)).
- API: no web API. Desktop SDK (.NET) and ODBC read access via the ODBC administrator ([Sage community, ODBC and SDK](https://communityhub.sage.com/ca/sage_50/f/soutien-technique/198721/exportation-de-vente-en-csv/530358); [SDK thread](https://communityhub.sage.com/ca/sage_50/f/general-discussion/101984/need-assistance-interfacing-using-can-net-sdk-need-to-create-customers-invoices-experienced-help-welcome)). ODBC driver bitness must match the application.
- Programme: sources conflict. A community answer says the SDK is free through the Sage Partner Hub ([developer licence thread](https://communityhub.sage.com/ca/sage_50/f/general-discussion/227809/developer-license-to-support-integration/562969)); a Sage North America programme document says there is a sign-up and annual fee and acceptance is at Sage's discretion ([Sage developer programme PDF](https://developer.sage.com/300/guides/Sage%20NA%20Developer%20Partner%20Program.pdf)). Whether Québec is excluded is not verified.
- Cost: desktop licence or subscription; not quoted.

### Xero

- API/auth: REST API, OAuth 2.0. Apps created on or after 2026-03-02 must use granular scopes; read-only is the `.read` suffix, for example `accounting.invoices.read` ([Apideck summary](https://www.apideck.com/blog/xero-scopes); [Xero granular scopes FAQ](https://developer.xero.com/faq/granular-scopes)). Confirm exact scope names in Xero's reference.
- Québec: Xero Canada lists GST/HST, BC PST, Manitoba RST, Saskatchewan PST and Québec QST return reports ([Xero Canada tax](https://www.xero.com/ca/features-and-tools/accounting-software/tax)). Programme eligibility for Canadian developers is not verified.
- Cost: since 2026-03-02 developer tiers are based on connected organisations and monthly data egress, billed in AUD ([Xero app plans and fees](https://developer.xero.com/pricing); [Xero pricing FAQ](https://developer.xero.com/faq/pricing-and-policy-updates)). Third-party figures disagree with Xero's single-organisation table; not quoted.

### Wave

- API/auth: GraphQL API at a single public endpoint, OAuth 2.0 for apps used by other people; a full-access token exists for personal or development use ([Wave OAuth guide](https://developer.waveapps.com/hc/en-us/articles/360019493652-OAuth-Guide); [Wave developer portal](https://support.waveapps.com/hc/en-us/articles/32752267432468-Wave-s-Developer-Portal)).
- Constraints: users can only grant access to businesses with an active Pro or Advisor plan (same sources). Wave is available only in the US and Canada ([Wave terms](https://www.waveapps.com/legal/terms-of-service-api-by-wave)). Whether Wave supports QST is not verified. Read-only scopes are not verified.
- Cost: the customer's Wave plan; the developer portal itself is not stated as paid.

### Zoho Books

- API/auth: REST API, OAuth 2.0, scopes per module and operation, including READ ([Zoho Books OAuth](https://www.zoho.com/books/api/v3/oauth/)). Canadian data-centre domains exist (`.ca`) ([Zoho Books API v4 intro](https://www.zoho.com/books/api/v4/introduction/)); a wrong data centre causes errors that look like auth failures ([Apideck guide](https://apideck.com/blog/how-to-integrate-with-the-zoho-books-api)).
- Québec: Zoho Books Canada generates GST/HST, QST and combined GST/HST-QST returns ([Zoho Canada tax](https://www.zoho.com/books/help/canada-tax)).
- Cost: Canadian pricing page lists API access in the Professional tier ([Zoho Books Canada pricing](https://zstatic.zohostatic.com/ca/books/pricing)); prices not quoted. Developer programme eligibility is not verified.

### Odoo

- API/auth: External JSON-2 API (new in 19.0), bearer API key, validated against the key owner's access rights; keys expire within three months. Available only on Custom plans, not One App Free or Standard ([Odoo external API](https://www.odoo.com/documentation/latest/developer/reference/external_api.html)). Self-hosted availability is not verified.
- Québec: the Canada localisation provides a Québec fiscal position and a separate reports module ([Odoo Canada localisation](https://www.odoo.com/documentation/19.0/applications/finance/fiscal_localizations/canada.html)). How QST is modelled is not verified.
- Read-only: by creating the key under a user with read-only rights.

## GST/QST CSV fallback

CSV with GST and QST as separate columns is the universal fallback for any product above, including those without an API. Per the sources:

- QBO exports GST/QST detail reports to Excel/CSV, with the caveat that taxes may arrive combined (see QBO row).
- Sage 50 exports some CSV but not historical ledger transactions.
- Xero and Zoho Books produce Québec QST reports.
- Acomba, Acomba GO and Avantage CSV export is not verified.

The platform's own GST/QST CSV export is a separate path with its own issue and is out of scope here. This record only states that the connector layer must be able to hand its data to that path.

## Québec API constraint and the desktop-control fallback

The documented constraint: Intuit's App Partner Program, the route to publish a QuickBooks Online app, was extended to Canada on 2025-11-03 excluding Québec ([Intuit blog](https://blogs.a.intuit.com/?p=35224); [FAQ](https://developer.intuit.com/app/developer/qbo/docs/get-started/partner-faq)). Beyond that, several Québec-common products have no public web API at all: Acomba GO and Avantage (none found) and Sage 50 (desktop SDK and ODBC only). The status after 2026-07-24 is not verified (the later FAQ version omits the sentence).

The accepted workaround, as written in issue #62: desktop control of a scoped local machine, meaning the agent operates the accounting application's own screen on a local machine limited to what the pilot needs, instead of calling a vendor API. This record does not specify the mechanism; the issue states the decision but no design. Constraints it must carry, from the project rules:

- Read-only and drafts only; no posting.
- Anything leaving the device passes the approval gate.
- Local services bind to loopback unless another device must reach them, with a token.
- A new outbound host or SDK is off by default, opt-in, and documented in the privacy text in the same PR.
- Desktop control of a client's machine is a consent question for each client; this record does not decide it.

## First pilot connector

Recommendation, pending the owner's decision (not a decision): **Acomba desktop through the ODBC module, read-only by connector discipline, with GST/QST CSV as fallback.**

Reasoning:

1. It is a Québec vendor with a documented developer route and a documented read access path (ODBC), so it does not depend on the Intuit programme that excludes Québec.
2. It fits the accepted desktop-control and local-first model: the data stays on the client's machine.
3. The risk is that the ODBC module is read/write. The connector must be SELECT-only and tested for that; if a restricted read-only database user cannot be set up, the fallback is CSV or reports.

Runner-up: **Xero**, which has an API with granular `.read` scopes, Québec QST reports, and tiered developer pricing, with no Québec exclusion found (programme eligibility still to confirm). It would be preferred if the pilot's accounting system is cloud-based.

What would change the answer: the pilot client's real software (see open question 1) overrides everything here; a pilot already on QBO would need the Intuit Québec position clarified first; if Acomba cannot give a developer key or read-only ODBC setup, Xero becomes first.

## Open questions for the owner

1. Which accounting software does the pilot notary actually run? Not known to this record; the pilot connector should follow the answer.
2. Is "Simple Comptable" a product name for Sage 50 Canada, or something else?
3. Is desktop control of a client machine acceptable under the client agreement, and who sets the scope?
4. Should someone ask Intuit developer support whether a Québec-based developer can publish a QBO app, since no source explained the exclusion?
5. Who contacts Acomba (developer programme, identification key) and Sage (SDK terms)? No account has been opened.
