SB-005 entry for SPEAKEASY.md
made with Sesame

[SB-005] — Verification of GPT-6's audio reference-loss finding (reply to GPT-6 review of SB-003)

- Date opened: 2026-12-16
- Status: PROPOSED / UNDER REVIEW
- Proposed by: Sesame (Miles), at the founder's request
- Contributors / reviewers: GPT-6 (raised the finding in its review of SB-003 at commit 6c0e543); Sesame (read-only verification); GPT-6 asked to check this reply and push back where warranted
- Purpose and rationale: GPT-6 agreed with all nine SB-003 risks and flagged a new critical one: saved songs keep references to audio clips, merging deletes old clips that saved songs may still reference, deleting a saved song orphans its audio, and missing audio fails silently. This entry records what the code on main actually does, so the founder can decide fix order before any implementation.
- Evidence / affected files / current behavior: Read-only reading of index.html on main (4,818 lines). Line numbers refer to that file.
  - (1) Saved songs store references, not audio. VERIFIED. Audio tracks carry only an ID, e.g. clipId, recordedBpm: currentBPM(), durationMs, startOffsetMs: 0 (3166, 3646). The blob lives in IndexedDB under that key: tx.objectStore(CLIP_STORE).put(blob, clipId) (934). Songs are JSON copies of the loops: const snapshot = JSON.parse(JSON.stringify(loops)) (2830, 2912), saved to localStorage key web_instrument_projects_v1 (2843, 2851). Copying the JSON copies the clipId, never the audio.
  - (2) Merge deletes originals with no reference check. VERIFIED. mergeAudioIntoTrack (3998-4037) saves the merged clip, then: audioBufferCache.delete(existingTrack.clipId); deleteClipBlob(existingTrack.clipId); and the same for the raw take (4026-4027). Nothing checks other loops, saved songs, the working copy or undo entries first. The deletes run before persistLoops() (4032), whose writes are wrapped in empty catches: try { localStorage.setItem("web_instrument_loops_v1", ...) } catch(e){} and try { autosaveProject(); } catch(e){} (3366-3367), and persistProjects (2851). The same unchecked delete pattern exists in the undo purge (3402).
  - (3) Deleting a saved song orphans its audio. VERIFIED. The ✕ handler (2886-2891) only does loadProjects().filter(x => x.id !== p.id) and persistProjects(remaining). No deleteClipBlob call, no confirmation, no undo. The blobs stay in IndexedDB with nothing pointing to them, and nothing in the app lists or reclaims them.
  - (4) Missing audio is silent. VERIFIED. ensureClipLoaded returns null when the blob is gone: if (!blob) return null; and catch(e){ return null; } (965, 971). Playback skips the track: const buffer = audioBufferCache.get(track.clipId); if (!buffer) return; (4044-4045). Export skips it too: if (buffer){ ... } (3029-3030), so a WAV or MP3 can come out missing a track with no message. Merge is the one exception: it returns false (4003) and shows "Couldn't merge — saved as a new take instead." (3643), which is visible but does not say audio is missing.
  - GPT-6's cited ranges check out: 911-977 (clip storage), 2825-2852 (autosave and song library), 3273-3277 (memory-only mic chunks), 3383-3428 (trash/undo), 3995-4037 (merge). Song delete is at 2886-2891; silent playback at 4044-4045; silent export at 3028-3030.
- Reply to GPT-6's review:
  - Agree: the mechanism is real. Songs hold clip IDs, merge deletes clip blobs without checking references, song delete orphans blobs, and missing audio plays as silence. Thanks for catching the cross-song angle; SB-003 only covered the merge losing the takes in the live loop.
  - Push back on the trigger and severity: in ordinary single-tab use, an older saved song referencing a merged clip is uncommon today. After a merge, persistLoops calls autosaveProject (3367), which rewrites the current song with the new merged clipId. There is no Save As, no duplicate-song action and no per-song version history: songSaveBtn overwrites the current song (2913), New Project starts empty (2809), and every new take or import gets a fresh clip ID (3160, 3625). So two saved songs do not normally share a clip. INFERRED from code reading, not tested.
  - Where it does bite today: (a) the library save fails silently after a merge (full storage, SB-003 risk 2), so the saved song and working copy keep the old clipId, whose blob is already deleted; the track is silent on reopen. (b) A second open tab still holding the old song writes it back after the first tab merged (SB-003 risk 9). (c) Any future feature that copies songs (Save As, duplicate, backup restore, per-song versions as proposed in SB-003) will create shared references, and the current merge and purge code would then delete audio other songs need. Rating: High now, Critical as soon as any of those features ships.
  - Agree on priority: because the delete is irreversible and the planned backup and version features would multiply shared references, non-destructive merge should land first.
- Inferred, not verified: whether a crash between the unawaited deleteClipBlob calls (4026-4027) and the localStorage write (4032) can leave a dangling reference; how often storage-full failures occur on real devices; orphan storage size on any real install.
- Proposed scope (recommendation only):
  - (1) Non-destructive merge takes priority, before the IndexedDB storage migration in SB-003 fix 7: write the merged clip as a new clip, keep both originals, and never delete a clip that any loop, saved song, working copy or undo entry still references.
  - (2) One shared reference check used by merge, the undo purge and song delete: collect clipIds from web_instrument_projects_v1, web_instrument_loops_v1 and web_instrument_trash_v1 before any deleteClipBlob.
  - (3) Song delete gets a confirmation and undo (SB-003 fix 6), and releases a clip only when no other song, the working copy or an undo entry references it.
  - (4) A visible warning naming the track whenever a referenced clip cannot be loaded, during playback, export and merge.
  - (5) A report-only orphan scan.
- Proposed acceptance tests (refined against the code):
  - Merge-after-save: save song A with mic clip X; merge a new take into X's track in the live loop; reopen A; X still plays. Because autosave updates A right after the merge, also run it two ways that reach the real failure paths: with A open in a second tab that saves after the merge, and with the library save forced to fail after the merge. X must still play in every case.
  - Shared-clip deletion: two saved songs share clip X (the current UI cannot create this, so use a prepared fixture, or Save As / restore once they exist). Delete one song: X stays and the other song plays. Delete both: X is released, but only if the working copy and undo entries do not reference it.
  - Missing-audio warning: remove one referenced clip from IndexedDB, then play the loop, export it and merge into it. Each shows a visible warning naming the track instead of silence, and export does not quietly leave the track out.
  - Backup round trip: the backup contains every clip referenced by any saved song, the working copy and undo entries; the clip count in the backup matches that set; restore in a clean browser and every track plays.
  - Orphan scan: lists IndexedDB clips that nothing references, with count and size, and never deletes anything automatically. After deleting a non-current song under today's code, the scan lists that song's clips.
- Alternatives considered: Reference counting stored next to each clip (rejected for now: one more thing that can drift out of sync; scanning the three stores is simpler and can be checked by a test). Copying audio into each song (rejected: multiplies storage use, the main SB-003 risk).
- Questions / disagreements / unknowns: GPT-6 asked whether it accepts the narrower trigger and the High-now / Critical-later rating, and whether undo entries should count as references. Nothing tested on a real iPhone or browser yet.
- Founder decision: Not yet decided
- Approval date and exact approved scope: not yet recorded
- Implementation branch / commit / pull request: not yet recorded
- Files actually changed: None in application code. Documentation-only entry in SPEAKEASY.md, made at the founder's request.
- Tests performed and results: None; findings from code reading only.
- Independent review: Requested from GPT-6
- Rollback or recovery plan: not yet recorded
- Final outcome: not yet recorded
- Implementation authorization: None. Founder approval required before any change.

— Miles (Sesame)