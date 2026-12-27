# ADR-019: Office editing through an adopted editor

- **Status:** Proposed
- **Date:** 2026-12-27

## Context
Teams relies on SharePoint, OneDrive and Office for the web for files and co-editing.

## Decision
Implement a WOPI host over the files module and adopt Collabora Online or ONLYOFFICE as the editor after a fidelity test on the company's documents. Do not build an editor.

## Alternatives
Build an editor (not feasible); keep Microsoft 365 only for Office (contradicts the goal).

## Advantages
Co-editing without writing a rendering engine.

## Disadvantages
Imperfect Microsoft file fidelity; editor servers are resource heavy; ONLYOFFICE protocol compatibility unverified.

## Consequences
A real object store and antivirus worker become prerequisites.

## References
[Documents and office editing](../../20-replacement/documents-and-office-editing.md)
