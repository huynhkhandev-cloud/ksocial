# Documents and Office Editing

Status: **Proposed.** In Microsoft 365, Teams files live in SharePoint and OneDrive and open in Office for the web. Replacing Teams therefore means replacing that file layer, not only chat.

## 1. Requirements
| ID | Requirement | Pri |
|---|---|---|
| REP-DOC-001 | Per-team and per-user file storage with folders, versions, trash and restore | P0 |
| REP-DOC-002 | Sharing: link or user, view or edit, expiry, password, revoke; org policy limits | P0 |
| REP-DOC-003 | Preview for common formats (images, PDF, Office files) | P0 |
| REP-DOC-004 | Real-time co-editing of documents, spreadsheets, presentations | P1 |
| REP-DOC-005 | Sync client for desktop | P2 |
| REP-DOC-006 | Virus scanning before download; quarantine | P0 |
| REP-DOC-007 | Retention, hold and eDiscovery over files | P0 |

## 2. Approach
- Keep the existing `files` module (presigned upload and download, tenant-scoped, scan status) as the storage API. It currently signs URLs with a custom HMAC format; moving to real object storage needs S3-compatible SigV4 and a real antivirus worker, which the backend does not have yet.
- Adopt an office editing server instead of building one. Collabora Online uses Microsoft's WOPI protocol, and Nextcloud's integration shows the pattern: a WOPI host provides file access and a WOPI client edits; the editor needs a public DNS name and a valid TLS certificate, and WOPI requests should be restricted to the editor server's IP addresses ([Nextcloud admin docs](https://docs.nextcloud.com/server/stable/admin_manual/office/configuration.html)). ONLYOFFICE offers co-editing (fast and strict modes, track changes, comments) but a Nextcloud-oriented source describes a download-URL and callback mechanism rather than WOPI, so its protocol is **Unverified**.
- KSocial implements the **WOPI host** endpoints over the files module (check file info, get file, put file, lock), with short-lived access tokens bound to user, file and tenant. Choose Collabora or ONLYOFFICE after a compatibility test with the company's real documents (Word, Excel macros, fonts, Vietnamese text).
- Format fidelity with Microsoft Office files is the main user-visible risk. Complex Excel (macros, pivot tables, Power Query) and PowerPoint animations will not be fully compatible. State this to the owner.

## 3. Collaboration extras
Teams "Loop", "Pages", "Wiki" and "Planner" equivalents are P2. A lightweight shared note or wiki page type on top of channels is proposed after the core is stable.

## 4. Risks
Fidelity gaps; editor server resource use; WOPI token security (scope, expiry, replay); document search indexing of file contents needs a text extraction pipeline.
