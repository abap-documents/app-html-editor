# HTML Editor

[Open HTML Editor](https://abap-documents.github.io/app-html-editor/)

Create report fragments and email bodies with escaped values. Import a Studio TXT file, supply NAME=value lines, leave the text field or choose Preview, then download the HTML fragment as `message.html.txt`. Save and restore versions during the session. Use sample data on Pages.

## Install with abapGit

Install these dependencies first, then this repository and start `Z2UI5_CL_HTML_EDITOR` in abap2UI5.

- [abap2UI5](https://github.com/abap2UI5/abap2UI5/tree/24a7703b76542c03cdf1b88826843f39f2b34adf)
- [ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit/tree/c5ce28796af47fb71d4bfbec6ece95b40ee49ef9)
- [abap-html](https://github.com/abap-documents/abap-html/tree/2e10187999674c974e8904814159e3a6d1c6a146)
- [abap-textblocks](https://github.com/abap-documents/abap-textblocks/tree/62d99514c47fa28e5496b92fef76688f8eb5f4b4)

Run `npm ci && npm test` at the root. In `web` run `npm ci && npm run build`, `npx playwright install chromium` and `npm test`.

## Document tools

[Studio](https://abap-documents.github.io/app-document-studio/) · [Guides](https://abap-documents.github.io/docs/) · [Templates](https://github.com/abap-documents/templates)

The shared workflows check Standard ABAP 7.50 syntax, transpiled unit tests and Chromium. SAP runtime compatibility and physical output remain unverified.

### ABAP versions

The compatibility workflow checks Cloud syntax and rewrites a copy for Standard ABAP 7.02. Run `npm ci && npm run prepare:deps && node scripts/compat.mjs` locally. Use the generated `702` branch with the corresponding [dependency revisions](.github/702.json) on older systems. Syntax checks do not verify SAP activation, UI5 runtime or platform-specific APIs.

Open this editor from a [Studio project](https://abap-documents.github.io/app-document-studio/projects.html) on the same origin. The editor consumes the transfer once in the same tab. Use synthetic data only. Return to Studio to change the source project.
