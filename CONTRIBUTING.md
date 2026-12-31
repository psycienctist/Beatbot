# Beat Bot — Contributor Operating Procedure

**Purpose:** Keep one authoritative Beat Bot application, ship approved improvements without unnecessary promotion steps, and preserve a reliable way to recover from mistakes.

**Repository:** `psycienctist/Beatbot`  
**Decision record:** See [SPEAKEASY.md](./SPEAKEASY.md), especially SB-012.

## 1. The one-app rule

Beat Bot has one authoritative application and one normal production address.

- The default branch, `main`, is the authoritative production source.
- Contributors change the actual application code. Do not substitute a detached mock-up, demo, sidecar, or parallel version and describe it as an update to Beat Bot.
- Do not ask the founder to hunt through branches, deployments, or alternate URLs to find the current app.
- Development branches may be used for safe implementation and recovery, but they are not separate products and do not replace the authoritative app.

## 2. Approval authorizes implementation and release

Before material work begins, record the proposed change and its scope in SPEAKEASY.

The founder's explicit approval of a defined scope authorizes the contributor to:
1. implement that change in the actual application;
2. run the relevant checks and correct problems within the approved scope; and
3. release the change to the normal production app once the contributor has sufficient evidence that it is successful.

**Do not add a routine preview-and-promotion stage or ask for a second approval to publish the same approved change.** The founder will test the live app using its normal address. If it behaves as planned, work continues without another ceremony.

Approval is limited to the recorded scope. A materially different feature, an expanded scope, a new data-handling practice, a permission change, a new paid service, or another consequential decision requires separate approval.

## 3. The one backup branch rule and scripted recovery points (founder decision, 2026-12-30, SB-014)

Beat Bot has exactly **one** backup branch: `backup`. Everyone (human or AI) uses it.

- **Never create another backup branch.** No dated, numbered, or per-feature backup branches (for example, no `backup/pre-something-2026-12-29`). The approved workflow may create immutable `known-good/` tags and dated literal snapshots when explicitly requested; these must never be overwritten.
- `backup` always holds the version of `main` from right before the most recent update.
- Do not commit work to `backup`. It is only ever overwritten with a copy of `main`.

### Every update to `main`, in this order

**Step 1 — Run the pre-change backup command** (this replaces the old `backup` branch and creates a non-overwriting recovery tag):

```bash
./scripts/pre-change-backup.sh before-your-change
```

The command fetches `origin`, copies `origin/main` into `backup`, confirms the two hashes are identical, and creates an annotated `known-good/` tag. It refuses to proceed with a dirty working tree or a duplicate tag.

**Step 2 — Confirm the backup matches `main`** (the two hashes must be identical). The script already performs this check; it can also be inspected manually:

```bash
git fetch origin
git rev-parse origin/main origin/backup
```

If they differ, stop and repeat Step 1. Do not touch `main` until they match.

**Step 3 — Apply the approved change to `main`:**

```bash
git checkout main
git reset --hard origin/main   # start from the exact current main
# ...make the approved change...
git add <files>
git commit -m "Clear description of the change"
git push origin main
```

**Step 4 — Check before calling it done.** At minimum, run a syntax check of every inline script in `index.html` (an extracted-script parse with `node --check` or equivalent). Then state plainly whether it has been tried in a real browser and on the founder's iPhone. A syntax check is not a runtime test.

**Step 5 — Record it** in SPEAKEASY.md (see section 8), including the commit `backup` points to.

**One change at a time.** If you push several commits for one approved change, take the backup once, before the first commit. Take a fresh backup before the next approved change.

### Rolling back

If an update breaks the app, first inspect the proposed rollback without changing anything:

```bash
./scripts/rollback-to-known-good.sh known-good/<tag-created-before-the-change>
```

To perform the live rollback, explicit confirmation is required:

```bash
ROLLBACK_CONFIRM=YES ./scripts/rollback-to-known-good.sh known-good/<tag-created-before-the-change> --push
```

The command uses `--force-with-lease`, refuses dirty local work, and does not overwrite `backup`. Then tell the founder exactly what was rolled back and why. Do not overwrite `backup` again until `main` is working, or the last good copy is lost.

### The live app is served from `main`

Since 2026-12-30, the live app at https://psycienctist.github.io/Beatbot/ is served by GitHub Pages directly from **`main`** (root folder). Every push to `main` goes live within a few minutes. That is the founder's decision: there is no preview stage. The founder tests the live app on the iPhone, and if it is broken, roll back by copying `backup` into `main` (above).

That is why the backup step is mandatory: copy `main` into `backup` before every push to `main`.

The `test` branch no longer serves anything. It is kept only as an old snapshot (the 2026-12-28 merge). Do not deploy from it or point Pages back at it.

## 4. Implement the real behavior

A visual change is not a completed feature when the underlying behavior has not changed.

- Connect controls to the actual application state, engine, data, and workflows they are meant to control.
- For example, changing the BPM display must change the real metronome/transport clock—not just the number shown on screen.
- Preserve existing user projects and original audio. Prefer reversible, non-destructive edits.
- Do not silently discard, overwrite, or migrate user data.
- Keep the application usable on its supported mobile devices; verify iPhone behavior when a change affects mobile interaction, audio, storage, or file handling.
- Do not claim that a prototype, static mock-up, source file, or successful build is a functioning application feature.

## 5. Verify before release

Run checks appropriate to the change. This may include:

- Syntax, lint, build, and automated tests.
- Targeted tests of the affected behavior.
- Regression checks for nearby functionality.
- Data-preservation, save/reload, export, and recovery checks when relevant.
- Real-device/browser checks when the behavior depends on device audio, touch, storage, downloads, or browser support.

A successful build alone does not prove that an audio feature works at runtime.

If checks fail, fix the issue within the approved scope. If a material failure or uncertainty remains, do not present the change as successful or release it as though verified. Tell the founder precisely what remains unresolved and why.

## 6. Release directly to the one production app

When the approved change has passed the relevant checks and no material unresolved issue remains:

- Release it to the production source without requiring routine founder review of a separate preview.
- Confirm that the production deployment completed and that the normal app address serves the intended revision.
- Check the critical changed behavior in the deployed application where technically possible.
- Record the production commit/deployment identifier and the evidence gathered.

If hosting is configured for automatic deployment from `main`, merging or updating `main` may trigger publication. Contributors must verify the actual deployment result; a Git commit alone is not proof that the live app updated.

**Hosting:** GitHub Pages serves the live app from `main` (see section 3). Cloudflare Pages is not set up; do not migrate hosting without founder approval. No preview environment is used.

## 7. Founder testing and rollback

After release, the founder tests the normal live application when convenient.

- If it works as agreed, no further approval or promotion action is required.
- If the founder reports that it is wrong, acknowledge the specific failure, restore the previous known-good revision from `backup` when appropriate (see section 3, Rolling back), and investigate.
- Do not make unrelated changes while diagnosing the reported issue.
- After a fix is ready, follow the same backup, implementation, verification, and direct-release procedure.

Rollback must restore the previous working application revision, not merely hide the changed control. If a change included a data migration or irreversible data operation, the rollback plan must address data recovery as well as code.

## 8. Keep the record accurate

Update SPEAKEASY after implementation. Record:

- The approved scope and approval date.
- Contributor(s).
- The commit `backup` pointed to before the change (the pre-change `main` commit).
- Actual files changed and resulting commit.
- Checks performed, with honest results.
- Known limitations and tests not performed.
- Production deployment result and identifier, if released.
- Any user-reported defect, rollback, and resolution.

Use precise status labels. Distinguish **implemented**, **tested**, **released**, and **verified in live use**. Never claim a test, deployment, or successful outcome without evidence.

Never place passwords, API keys, tokens, private credentials, or sensitive user data in source files, issues, commit messages, or documentation.

## 9. Contributor checklist

Before work:
- [ ] Is the requested change recorded in SPEAKEASY?
- [ ] Is the founder's approval explicit and is the scope clear?
- [ ] Did I copy current `main` into `backup` and confirm the two hashes match? (No other backup branches.)

Before release:
- [ ] Did I change the real application rather than a disconnected demonstration?
- [ ] Does the underlying behavior work, not merely the interface?
- [ ] Did I run and record the relevant checks?
- [ ] Are material failures and uncertainties resolved or clearly reported?
- [ ] Is the release within the approved scope?

After release:
- [ ] Did I verify the production deployment and normal app address?
- [ ] Did I record the commit, deployment, tests, and outcome in SPEAKEASY?
- [ ] Can the previous working revision be restored if the founder finds a defect?

---

**The governing principle:** One app, one normal address, approved improvements released directly, and a recoverable history behind every change. The contributor is responsible for doing the work carefully; the founder should not have to manage the machinery of versions and deployments.
