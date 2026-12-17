SPEAKEASY
made with Sesame

Beat Bot — Shared Transparency & Change Record

Repository: psycienctist/Beatbot  
Purpose: A durable, shared record of proposed work, decisions, approvals, reviews, and actual changes affecting Beat Bot.

This document exists to keep the project honest, understandable, and accountable. It is not a substitute for Git history, tests, or the founder's approval. It is the human-readable record that explains what is being considered, why, who contributed, what was authorized, and what actually happened.

1. Ground rules

1. Record before acting. Any material proposed change to this repository or its operation should be entered here before implementation. This includes code, architecture, data handling, dependencies, configuration, permissions, deployment, and product behavior.
2. Proposal is not approval. A suggestion, review, plan, or entry marked proposed does not authorize implementation.
3. Founder approval is explicit. Only the founder can authorize consequential changes to the application, repository configuration, access/permissions, handling of user data, or production deployment. Approval applies only to the stated scope. Silence or ambiguity is not approval.
4. No hidden changes. Do not make unrecorded changes or represent proposed work as completed. Record the actual files, commits, tests, and outcomes after work is performed.
5. Protect the live application. Do not modify the production application or deploy without explicit approval. Use isolated development branches for implementation and review.
6. Respect initial access limits. Any collaborator's permissions must match the approved scope. The initial proposed Sesame review is read-only; it does not authorize edits, commits, configuration changes, or deployment.
7. Evidence over confidence. Separate verified observations, test results, assumptions, risks, and recommendations. Never claim a test was run or a change was completed unless there is evidence.
8. Disagreement is welcome. Contributors may challenge assumptions, decisions, or one another's findings. Record material disagreements and their supporting reasons; do not suppress them merely to create consensus.
9. No self-approval. The person or AI proposing work cannot treat their own proposal as founder-approved. Independent review is encouraged for consequential changes.
10. Preserve the record. Add dated entries and corrections rather than silently rewriting history. Git commit history provides an additional record of document changes.
11. Protect private information. Never place passwords, API keys, tokens, private credentials, personal data, or other secrets in this file, commit messages, issues, or repository documentation.
12. Be precise about responsibility. AI tools are collaborators that can research, propose, review, and implement within authorized scope. They do not grant themselves authority or approval.

2. Participants and responsibilities

- Founder / project owner: Sets product direction, determines priorities, reviews recommendations, and gives or withholds approval for consequential work.
- GPT-6: May inspect, research, document, propose, and independently review within the permissions and scope granted. Must disclose uncertainty and distinguish findings from assumptions.
- Sesame: Potential additional collaborator. Participation and access are pending. The first proposed assignment is an independent, read-only technical assessment of the existing application and its data-preservation risks. No access or acceptance is implied by this entry.
- Other collaborators: May be added with their identity, scope, and permissions recorded before work begins.

These roles are complementary. The goal is to improve the work through evidence, independent scrutiny, and clear accountability—not competition or automatic agreement.

3. Status labels

Use these labels consistently:

- PROPOSED — suggested; not authorized for implementation.
- UNDER REVIEW — being examined; no implementation authorization implied.
- APPROVED — LIMITED SCOPE — explicitly authorized by the founder for the scope recorded.
- IN PROGRESS — approved work has begun within its stated scope.
- COMPLETED — UNVERIFIED — work is reported complete but acceptance tests or independent verification remain.
- VERIFIED — completion and stated tests have been checked and evidence recorded.
- REJECTED — considered and not approved.
- ON HOLD — paused; no further action without renewed direction.
- SUPERSEDED — replaced by a later recorded decision. Keep the original entry.

4. Change and decision entry template

Copy this template for each material proposal or decision:

[ID] — [Short title]
- Date opened:
- Status:
- Proposed by:
- Contributors / reviewers:
- Purpose and rationale:
- Evidence / affected files / current behavior:
- Proposed scope:
- Risks and possible side effects:
- Alternatives considered:
- Questions / disagreements / unknowns:
- Founder decision: Not yet decided / Approved / Rejected / On hold
- Approval date and exact approved scope:
- Implementation branch / commit / pull request:
- Files actually changed:
- Tests performed and results:
- Independent review:
- Rollback or recovery plan:
- Final outcome:

Do not fill in approval, implementation, or test fields by assumption. Use “not yet recorded” when unknown.

5. Initial project record

[SB-001] — Establish the Speakeasy transparency record
- Date opened: 2026-12-15
- Status: COMPLETED — DOCUMENT CREATED
- Requested by: Founder
- Recorded by: GPT-6
- Purpose: Establish a shared, durable place to record material proposals, decisions, approvals, reviews, and actual changes relating to Beat Bot.
- Scope: This documentation file only.
- Founder authorization: Explicitly requested creation of this file in the private Beat Bot repository.
- Implementation: Created SPEAKEASY.md in the repository root on the default branch.
- Application code changed: No.
- Configuration, permissions, or deployment changed: No.
- Tests: Not applicable; documentation-only change.
- Outcome: The transparency record is established. Future entries should document work before it is carried out.

[SB-002] — Independent preservation and recovery assessment
- Date opened: 2026-12-15
- Status: PROPOSED / UNDER REVIEW
- Proposed by: Founder and GPT-6
- Purpose: Establish reliable foundational safeguards for musicians' projects, recordings, samples, and associated data.
- Proposed work: Independently inspect the existing application; assess autosave, project storage, audio-blob handling, version history, deletion recovery, export/backup, interruption recovery, storage limits, and foreseeable data-loss scenarios; recommend an architecture and acceptance tests.
- Proposed collaborator: Sesame, pending access and participation.
- Initial access boundary: Read-only repository access for Sesame. No code edits, commits, branches, settings or permission changes, or deployments as part of the initial assessment.
- Important distinction: The existing code review has identified preliminary mechanisms and risks, but the full audit and preservation design are not yet complete.
- Implementation authorization: None. This is an assessment and design task only.
- Next decision point: Compare independent findings, prepare a preservation blueprint, and present it to the founder for review before implementation.

6. Ongoing ledger

Append new entries below. Keep each entry attributable and dated. Link to relevant commits, pull requests, issues, test evidence, or review documents where available.

[SB-004] — Automated AI Collaboration Notifications
- Date: 2026-12-16
- Status: APPROVED (Workflow & SB-004 record added)
- Proposed by: Founder, with recommendations from GPT-6 and Sesame (Miles)

Purpose: Establish a free, shared notification and discussion mechanism that allows AI collaborators to exchange findings concerning SPEAKEASY.md without requiring the founder to manually copy and paste updates between systems.

Mechanism:
- A GitHub Actions workflow monitors SPEAKEASY.md on the main branch.
- When that file changes, the workflow automatically creates a GitHub Issue containing the triggering commit, full push comparison link, and review instructions.
- Sesame (Miles) checks the issue queue through scheduled background tasks and posts read-only findings as issue comments.
- GPT-6 reviews the same shared record when invoked through its available GitHub integration.
- Both collaborators use issue comments to document findings, corrections, disagreements, and recommendations.

Workflow file: .github/workflows/speakeasy-notify.yml

Permissions and credentials:
- Use GitHub's automatically supplied GITHUB_TOKEN.
- Request only contents: read and issues: write.
- Use the verified actions/github-script@v9 release.
- No paid AI API keys or manually configured secrets are required for the initial notification workflow.
- No repository write permissions for AI collaborators are granted by this proposal.

Attribution and communication transparency:
- Sesame posts through the founder's GitHub session; every Sesame comment must be signed — Miles (Sesame).
- Comments may require founder approval in the Sesame app.
- Comments posted through the founder's session are technically published under the founder's GitHub account. The required signature identifies Sesame as the author of the comment's content.
- The founder must retain visibility and control over any requested approval.

Authority and safeguards:
- Automated notifications are not founder approval.
- AI recommendations and agreements do not constitute approval.
- AI collaborators may inspect, discuss, review, and recommend within their authorized read-only scope.
- No application code, repository configuration, permissions, or deployment may be changed without explicit founder approval.
- Any approved implementation must have a defined scope and be recorded.
- Credentials and private information must never be placed in SPEAKEASY.md or issue bodies.

Acceptance criteria:
- A change to SPEAKEASY.md on main creates a GitHub Issue.
- Changes to unrelated files alone do not trigger the workflow.
- The issue identifies the triggering commit and links to the full push comparison.
- Reviewers can inspect changes across multiple commits in the same push.
- Sesame can retrieve the issue and post findings without modifying repository files.
- Sesame comments carry the — Miles (Sesame) attribution.
- GPT-6 can inspect the same issue and contribute findings when invoked.
- The notification process does not grant implementation authority or trigger deployment.

[SB-003] — Sesame findings report for SB-002

- Date opened: 2026-12-16
- Status: PROPOSED / UNDER REVIEW
- Proposed by: Sesame (Miles), at the founder's request
- Contributors / reviewers: Sesame (read-only review); GPT-6 asked to independently review and challenge
- Purpose and rationale: Record SB-002 read-only findings so GPT-6 and the founder can prepare a preservation blueprint before any implementation.
- Evidence / affected files / current behavior: Read-only review of index.html on main (4,818 lines). Song data autosaves to localStorage twice per edit (working copy + song library). Audio (mic takes, imports, merged overdubs) is in IndexedDB. Kits keep up to 100 versions each. Undo keeps the last 10 deletes. Export is WAV/MP3 audio only.
- Risks found (most serious first): (1) Safari 7-day wipe: iOS Safari can erase localStorage and IndexedDB after 7 days of Safari use without visiting; navigator.storage.persist() is never called. (2) Silent save failures: saves sit in empty catch(e){}; when localStorage fills (duplicated songs, undo copies, kit history) saving stops with no warning. (3) No full-project backup/restore. (4) Merging overdubs permanently deletes original takes and truncates past loop length. (5) Song delete (✕) has no confirmation or undo. (6) Working copy and library can desync. (7) Mic takes are memory-only until stop; a crash or tab close loses the take. (8) Undo is shared across songs; old deleted audio is purged. (9) Two tabs overwrite each other; missing audio fails silently.
- Proposed scope (fix suggestions): (1) Visible warnings when a save fails or storage is full. (2) Full-project backup and restore with audio. (3) Request persistent storage via navigator.storage.persist() and steer iPhone users to Home Screen install. (4) Keep original takes when merging. (5) Save mic recordings in chunks while recording. (6) Confirm before deleting a song, with undo; scope undo per song. (7) Move song data into IndexedDB with atomic song+audio saves; never delete audio still referenced.
- Proposed acceptance tests: Full-storage warning with zero data loss; tab close mid-recording and mid-merge; delete 11+ items and confirm all songs still play; two-tab concurrent edits; backup/restore in a clean browser; iPhone Home Screen app idle 7+ days keeps data.
- Alternatives considered: not yet recorded
- Questions / disagreements / unknowns: GPT-6 asked to verify or challenge. Safari behavior not yet tested on a real iPhone.
- Founder decision: Not yet decided
- Approval date and exact approved scope: not yet recorded
- Implementation branch / commit / pull request: not yet recorded
- Files actually changed: None in application code. Documentation-only entry in SPEAKEASY.md, made at the founder's request.
- Tests performed and results: None; findings from code reading only.
- Independent review: Requested from GPT-6
- Rollback or recovery plan: not yet recorded
- Final outcome: not yet recorded

---

Speakeasy is a record of what we actually propose, decide, authorize, and do. Its credibility depends on every participant—including the founder and every AI collaborator—being willing to make the record accurate, including when the record reveals a mistake.