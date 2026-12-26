# HTML Editor

> **Moved.** The HTML Editor is part of [app-textblock-editor](https://github.com/abap-documents/app-textblock-editor) from its 0.6.0, as the **Email frame** of the Text Block Editor: the page is served at <https://abap-documents.github.io/app-textblock-editor/?frame=1>, and on your system it is `?app_start=z2ui5_cl_text_editor&frame=1`. The frame produces the HTML `z2ui5_cl_html_editor` produced, and the editor there also writes PDF and Word. This repository stays for the tag v0.5.0 and redirects its page. Remove this package before installing app-textblock-editor 0.6.0.

[Open the editor](https://abap-documents.github.io/app-textblock-editor/?frame=1)

Create report fragments and email bodies with escaped values. Import a Studio TXT file, supply NAME=value lines, leave the text field or choose Preview, then download the HTML fragment as `message.html.txt`. Save and restore versions during the session. Use sample data on Pages.

## Install with abapGit

Install these dependencies first, then this repository and start `Z2UI5_CL_HTML_EDITOR` in abap2UI5.

- [abap2UI5](https://github.com/abap2UI5/abap2UI5/tree/24a7703b76542c03cdf1b88826843f39f2b34adf)
- [ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit/tree/c5ce28796af47fb71d4bfbec6ece95b40ee49ef9)
- [abap-html](https://github.com/abap-documents/abap-html/tree/663a327b21f555124bf38478764d2662568485fa)
- [abap-textblocks](https://github.com/abap-documents/abap-textblocks/tree/b21214f7f1883cb5d566e731c11920d4d45cf47f)

Run `npm ci && npm test` at the root. `web` holds the notice that redirects: `npm ci && npm run build`, `npx playwright install chromium` and `npm test` there check that it leads to the editor.

The scripts of the root come from [`@abap-documents/tools`](https://github.com/abap-documents/.github/tree/main/tools/app), which `package.json` names by commit.

## Document tools

[Studio](https://abap-documents.github.io/app-document-studio/) · [Guides](https://abap-documents.github.io/docs/) · [Templates](https://github.com/abap-documents/templates)

The shared workflows check Standard ABAP 7.50 syntax, transpiled unit tests and Chromium. SAP runtime compatibility and physical output remain unverified.

### ABAP versions

The compatibility workflow checks Cloud syntax and rewrites a copy for Standard ABAP 7.02. Run `npm ci && npm run prepare:deps && npx adoc-app-compat` locally. Use the generated `702` branch with the corresponding [dependency revisions](.github/702.json) on older systems. Syntax checks do not verify SAP activation, UI5 runtime or platform-specific APIs.

`abaplint.jsonc` names every rule. The compatibility script reads it as plain JSON, so the reasons for the rules set to `false` are here:

- `object_naming`, `class_attribute_names`, `method_parameter_names`, `local_variable_names` and `no_prefixes` ask for other names than this source uses.
- `no_public_attributes`: abap2UI5 binds public attributes only.
- `line_break_multiple_parameters` and `keep_single_parameter_on_one_line` break the layout of the view chains.
- `no_inline_in_optional_branches` contradicts `prefer_inline` for the loops of `build`.
- `prefer_raise_exception_new` needs ABAP 7.52.

A [Studio project](https://abap-documents.github.io/app-document-studio/projects.html) opens the editor at its new address.

## 0.3.0

Return processed editor fields to the originating Studio project.

Use Preview or another editor action before choosing Return snapshot to Studio. The browser sends the latest processed field values back to the same tab, not an uploaded file. Save a project revision there. The standalone editor never creates a return transfer.

## 0.4.0

Add a tools menu, navigation between editors and local text undo and redo.

Use Alt+M to open the menu. Alt+Z and Alt+Y step through the last 50 text input events on still-mounted fields. Re-rendered controls, files and server actions are outside that history. Process the edited data with Preview before returning to Studio. Menu links open separate tabs.
