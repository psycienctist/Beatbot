# Beat Bot

> **Contributors (human or AI): read [CONTRIBUTING.md](./CONTRIBUTING.md) before changing anything.** There is one backup branch, `backup`. Before every update to `main`, copy `main` into `backup`, then push the change to `main`. Do not create any other backup branches. Pushing to `main` updates the live app at https://psycienctist.github.io/Beatbot/.

## Pre-change backup and rollback commands

Before beginning a material change, create a verified recovery point from the current remote `main`:

```bash
./scripts/pre-change-backup.sh before-preset-work
```

This updates the existing `backup` branch, verifies that it matches `origin/main`, and creates an annotated tag under `known-good/`. The command refuses to run with uncommitted changes or if the requested tag already exists. The requested literal baseline snapshot for 2026-12-30 is preserved at [`backups/main-2026-12-30/index.html`](./backups/main-2026-12-30/index.html).

To inspect a rollback without changing anything, run:

```bash
./scripts/rollback-to-known-good.sh known-good/2026-12-30-before-preset-work
```

To perform a live rollback, use the exact tag and explicit confirmation. This force-updates `origin/main`, which updates the live GitHub Pages app:

```bash
ROLLBACK_CONFIRM=YES ./scripts/rollback-to-known-good.sh known-good/2026-12-30-before-preset-work --push
```

After a live rollback, verify the app and record the event in `SPEAKEASY.md`.

## Shared Audio & Sampling Architecture Specification

**Version:** 0.1 — Initial technical specification  
**Status:** Proposed architecture; not yet implemented  
**First implementation:** The Chopping Block  
**Repository:** `psycienctist/Beatbot`  
**Baseline branch:** `main`

---

## 1. Purpose and architectural principle

Beat Bot will have one shared audio and sampling foundation, accessible to every instrument.

The Chopping Block is a standalone instrument and workspace. Its sampling capabilities are shared Beat Bot infrastructure, not technology exclusive to that instrument.

This architecture must allow musicians to:

- Import and preserve original audio.
- Divide recordings into reusable sample fragments, or chops.
- Assign samples to pads, keys, and instrument-specific controls.
- Manipulate and perform samples in real time.
- Reuse the same samples across multiple instruments.
- Record and reproduce sample performances.
- Preserve projects, sample relationships, and performance data.

The architecture must prevent individual instruments from developing incompatible sampling systems.

### Fundamental distinction

**The shared engine provides capabilities. Instruments determine how musicians use those capabilities.**

A drum kit, piano, guitar, DJ instrument, and The Chopping Block may all use the same sample, but each can interpret and perform it differently.

---

## 2. Current application audit

The following findings come from a static inspection of the current main branch. They establish what is present in the code, not what has been verified through live browser or iPhone testing.

### Existing capabilities

| Capability | Current implementation |
|---|---|
| Audio engine | Web Audio API and a shared AudioContext |
| Sound generation | Procedural synthesis using oscillators, filters, noise and envelopes |
| Drum sounds | Procedurally generated drum voices and customizable kits |
| Tonal instruments | Synthesized piano, classical, lead, pad and grime sound families |
| Audio import | Local audio files decoded into AudioBuffers |
| Audio storage | Original imported audio blobs stored in IndexedDB |
| Track organization | Loops containing independent audio or synthesized tracks |
| Mixer | Per-track and per-loop EQ, volume and pan |
| Recording | Synthesizer event recording and microphone recording |
| Overdubbing | Recorded takes can be added to existing loops |
| Project saving | Automatic project snapshots using localStorage |
| Undo | Persistent deletion recovery for a limited number of items |
| Export | WAV and MP3 mixdown, loop and individual-track export |

### Important implementation details

**Imported audio**

The application currently imports an audio file as a new loop containing an audio track. It decodes the recording into an AudioBuffer, stores the original file in IndexedDB and references it using a clip ID.

This is a useful starting point, but it is not yet a sample library.

There is no dedicated interface for chopping that recording into reusable regions or mapping those regions to instrument controls.

**Sound generation**

The existing piano and other tonal instruments use synthesized waveforms and sound-generation functions. The drum kits also use procedural synthesis.

These systems should remain available. Sampling should expand the instrument architecture, not replace the existing synthesis capabilities.

**Recording**

Synthesized performances are represented by timed note-on, note-off and drum-hit events. Microphone recordings are stored as audio clips.

The existing system also supports count-in, recording-length controls, quantization and overdubbing. This is useful infrastructure, although it does not yet capture sample-specific performance events or continuous expressive automation.

**Persistence**

Loop and project metadata are stored in localStorage. Imported audio blobs are stored separately in IndexedDB.

This means project data depends on references to separately stored audio assets. A more comprehensive asset-management and recovery system will be necessary as the sample library grows.

**Export**

Pull request #1, which added offline WAV/MP3 export for mixdowns, loops and individual tracks, was merged into main on December 14, 2026.

The implementation uses OfflineAudioContext for rendering. MP3 encoding currently loads the lamejs library from a CDN.

The existing automated workflow checks implementation markers and JavaScript syntax. Actual audio fidelity and iOS Safari download behavior have not yet been verified.

### Missing capabilities

The current application does not yet contain:

- A dedicated shared sample library.
- A sample-chopping workspace.
- Non-destructive sample-region editing.
- Sample assignments to pads and keyboard zones.
- A shared sample playback service exposed to instruments.
- Sample-specific performance recording.
- Continuous expressive automation for sample manipulation.
- Instrument-independent sample mappings.
- A complete asset-management and recovery system.

**Conclusion:** Beat Bot already has an audio engine, audio import, audio storage, recording, mixing and export foundations. The shared sampling engine will be a new architectural layer built on and integrated with those foundations.

---

## 3. Proposed architecture

The system will consist of shared services with clearly separated responsibilities.

### A. Sample Asset Repository

Responsible for importing, identifying, storing and retrieving original audio.

Every imported recording receives a permanent internal asset ID.

Asset metadata should include:

- Asset ID.
- Original filename.
- Audio format.
- Sample rate.
- Number of channels.
- Duration.
- File size.
- Import date.
- Optional descriptive tags.
- Optional source and licensing information.

The original audio must remain immutable.

### B. Sample Region and Chop Editor

Responsible for defining and manipulating sections of an original recording.

A chop should be a reference to a section of an existing audio asset, not a separate destructive edit of the original.

Each region should store:

- Source asset ID.
- Start position.
- End position.
- Optional loop start and end.
- Name and optional tags.
- Optional transient or beat markers.
- Processing settings.

Use audio-frame positions internally where practical, rather than relying exclusively on rounded milliseconds.

The editor should support:

- Manual chopping.
- Suggested automatic chopping.
- Trimming.
- Previewing individual chops.
- Renaming and rearranging chops.
- Reversing playback.
- Pitch and speed adjustments.
- Loop-point editing.

Automatic chopping must assist the musician, not make musical decisions on their behalf. A transient detector may identify possible boundaries, but the musician must retain control over the final result.

### C. Sample Mapping Service

Responsible for assigning samples and regions to instrument controls.

A sample can be assigned to:

- A drum pad.
- A keyboard key.
- A keyboard range.
- A velocity layer.
- An instrument-specific performance control.

Mappings belong to instrument configurations, not to the original sample itself.

This allows the same sample to have multiple independent uses.

### D. Sample Playback Engine

Responsible for actually playing samples.

It must support:

- One-shot playback.
- Gate/hold playback.
- Loop playback.
- Pitch adjustment.
- Playback-speed adjustment.
- Reverse playback.
- Adjustable playback start and end.
- Simultaneous sample voices.
- Voice release and stopping.
- Retriggering.
- Optional choke groups.
- Per-voice and per-instrument processing.

One important technical distinction: ordinary playback-rate changes alter both pitch and duration. Pitch shifting without changing duration is a separate, more demanding processing capability. These must be represented as different operations rather than treated as interchangeable controls.

### E. Performance Recording Service

Responsible for recording what the musician actually performs.

It must capture more than the resulting audio.

Sample-performance events should eventually record:

- Sample and region references.
- Trigger time.
- Pad or key identity.
- Velocity.
- Duration or release.
- Pitch.
- Playback speed.
- Reverse state.
- Loop state.
- Playback start position.
- Relevant effect and expression changes.

Continuous controls should be represented as automation data.

This makes performances editable and reproducible rather than merely recordings of an audio output.

### F. Project and Asset Persistence

Responsible for preserving the relationship between:

- Original recordings.
- Chops and regions.
- Sample mappings.
- Instrument presets.
- Performance events.
- Automation.
- Tracks and projects.

The project must never silently lose a sample because an item was renamed, reorganized or reused elsewhere.

---

## 4. Data relationships

The following is the proposed logical data model.

| Concept | Responsibility |
|---|---|
| Audio Asset | An immutable original recording. |
| Sample Region | A reference to a defined portion of an Audio Asset. |
| Sample Mapping | An assignment of one or more Sample Regions to a pad, key, keyboard range or other instrument control. |
| Instrument Preset | An instrument-specific collection of mappings and performance settings. |
| Sample Voice | An active instance of a Sample Region being played. |
| Performance Event | A recorded instruction to trigger, release or manipulate a Sample Voice. |
| Automation Lane | A time-based record of changing expressive parameters. |

The relationship is:

`Audio Asset → Sample Regions → Instrument Mappings → Sample Voices → Performance Events`

Multiple instruments can reference the same Audio Asset and Sample Regions without maintaining separate copies of the underlying sampling system.

---

## 5. Instrument integration

Every instrument should have access to the shared services through an instrument-specific adapter.

### The Chopping Block

The first complete implementation and primary proving ground.

It should provide:

- Sample import and organization.
- Waveform display.
- Manual and automatic chopping.
- Pad performance mode.
- Keyboard performance mode.
- Live sample manipulation.
- Sample mapping and customization.
- Performance recording.
- Access to the shared Chop Library.

Both pads and keyboard must be available, with the musician choosing the preferred performance surface.

Expressive manipulation should coexist with performance rather than requiring the musician to stop playing to edit every parameter.

### Drums

The drum instrument should be able to:

- Assign imported samples to individual pads.
- Build custom kits from shared samples.
- Layer samples with existing synthesized drum sounds.
- Trigger samples simultaneously.
- Use choke groups and other drum-specific behavior.

### Piano and keyboard instruments

Keyboard instruments should be able to:

- Play one sample chromatically.
- Map different samples across keyboard ranges.
- Support root-note assignment.
- Support velocity layers.
- Preserve independent instrument mappings.

### Guitar and other expressive instruments

The shared engine should eventually support sampled articulations, including:

- Plucks.
- Slides.
- Harmonics.
- Sustained articulations.
- Alternative playing techniques.

The instrument determines how those articulations respond to performance controls.

### DJ / Turntables

The DJ instrument should be able to access the same library for:

- Cueing.
- Looping.
- Scratching.
- Reversing.
- Chopping.
- Live sample rearrangement.

It should not require a separate sample-import or storage system.

---

## 6. Technical implementation principles

### Audio engine separation

The current application relies on shared global audio variables, including `audioCtx`, `activeDest`, `currentDest()` and `renderOffsetTime`.

The offline export implementation temporarily swaps the active audio context to reuse existing synthesis functions.

This works as a practical technique in the current implementation, but it is not the ideal foundation for a growing multi-instrument sample engine.

**Recommendation:** Introduce a clear audio-engine interface that passes the relevant audio context, destination and scheduling information explicitly to playback components.

The shared sample engine should not depend on temporarily replacing global audio state.

This should be introduced incrementally. We should not rewrite the existing audio engine all at once.

### Storage

Use IndexedDB for audio assets and other substantial binary data.

Use lightweight project metadata and references for project organization. Avoid putting audio data into localStorage.

The current clip-storage implementation provides a starting point, but the future asset repository should have explicit versioning, integrity checks and migration procedures.

### Playback and timing

Sample triggering must be accurate enough for musical performance.

The existing application uses timer-based loop scheduling. The sampling architecture should establish a more reliable audio scheduling interface so that sample triggers and synthesized voices can share a common musical timeline.

We should test latency, timing stability and simultaneous touch performance on actual iPhones before committing to more advanced real-time processing.

### Processing

Keep the original audio intact.

Where practical, store processing as editable parameters or instructions rather than permanently modifying the source.

Advanced processing such as pitch-preserving time stretching or granular manipulation should be introduced only after the basic playback engine is reliable.

### Compatibility

The system must account for mobile browser limitations, especially iOS Safari:

- Audio-context lifecycle and suspension.
- Memory use for large recordings.
- Simultaneous sample playback.
- Touch responsiveness.
- File import behavior.
- Offline export and download behavior.

---

## 7. Development sequence

The implementation should proceed in stages.

### Stage 0 — Protect and validate the current application

- Preserve the current main baseline.
- Verify the merged audio-export implementation.
- Test current recording, playback, import, saving and export behavior.
- Test on an actual iPhone.
- Identify existing audio regressions before adding new functionality.

### Stage 1 — Establish the shared data architecture

- Define the asset and region data models.
- Define stable asset IDs.
- Define sample mappings and instrument references.
- Establish storage and migration rules.
- Define the shared engine interfaces.

No major interface redesign is required at this stage.

### Stage 2 — Build the shared sample engine

- Import and decode audio.
- Store original assets.
- Retrieve assets reliably.
- Play sample regions.
- Support multiple simultaneous voices.
- Implement basic playback modes.
- Verify sample playback through a small test harness.

### Stage 3 — Build The Chopping Block

- Create the standalone workspace.
- Add waveform visualization.
- Add manual chopping.
- Add automatic boundary suggestions.
- Add pad and keyboard performance modes.
- Add sample manipulation controls.
- Record sample performances.

### Stage 4 — Prove cross-instrument sharing

Use the same imported sample in:

1. The Chopping Block.
2. A drum kit.
3. A keyboard instrument.

Verify that the sample remains one shared asset while each instrument maintains its own mapping and behavior.

### Stage 5 — Expand instrument integration

Add guitar articulations and DJ functionality, followed by other instruments as appropriate.

The shared engine should be extended only when a genuine new requirement emerges, not duplicated for each new instrument.

---

## 8. Acceptance tests

The architecture should not be considered proven until the following tests pass.

### Shared asset tests

- Import an audio recording.
- Create multiple chops from it.
- Assign those chops to pads.
- Assign the same chops to keyboard keys.
- Use the same original recording in another instrument.
- Confirm that editing one instrument’s mapping does not alter another instrument’s mapping.
- Confirm that the original recording remains intact.

### Performance tests

- Trigger multiple samples simultaneously.
- Record pad and keyboard performances.
- Record expressive changes.
- Replay the performance.
- Export the resulting track.
- Verify that the exported audio matches the expected performance.

### Persistence tests

- Save a project containing multiple sample assets.
- Close and reopen the application.
- Reload the project.
- Confirm that all samples, chops, mappings and performances are restored.
- Rename and reorganize library items.
- Confirm that project references remain valid.

### Mobile tests

- Test on an actual iPhone.
- Test rapid pad triggering.
- Test simultaneous touches.
- Test switching between pads and keyboard.
- Test sample playback while changing instruments.
- Test longer recordings and larger audio files.
- Test memory behavior and recovery after interruption.

### Architectural proof

The definitive test is:

Import one recording into The Chopping Block, create several chops, use those chops in a drum kit, play them through a keyboard, and access them in the DJ instrument—all through the same underlying sample engine and library.

No separate import systems. No incompatible sample formats. No unnecessary copies of the sampling technology.

---

## 9. Risks and safeguards

| Risk | Safeguard |
|---|---|
| Existing audio behavior breaks during refactoring | Incremental migration and regression tests |
| Large sample libraries exceed browser storage | Storage accounting, quotas and recovery handling |
| Project references become invalid | Stable IDs and integrity checks |
| Audio timing becomes inconsistent | Shared scheduling interface and timing tests |
| Advanced processing introduces latency | Introduce processing capabilities in stages |
| Instruments become tightly coupled | Instrument adapters and shared service boundaries |
| Original recordings are overwritten | Immutable source assets and non-destructive editing |
| Export behavior regresses | Preserve and independently test the merged export implementation |

---

## 10. Decisions and boundaries

### Established decisions

- The Chopping Block is the launch name.
- It is a standalone instrument and workspace.
- Its sample engine is shared across Beat Bot.
- Both pad and keyboard performance modes are required.
- Expressive manipulation should coexist with performance.
- Original recordings must be preserved.
- Sample editing should be non-destructive.
- Instruments should maintain their own mappings while sharing the underlying assets and services.

### Proposed technical decisions

- Stable asset IDs.
- Sample regions referencing original audio.
- IndexedDB-backed asset storage.
- Shared sample playback and mapping services.
- Instrument-specific adapters.
- Explicit audio-context and scheduling interfaces.
- Versioned project and asset data.
- Event-based sample performance recording and automation.

### Not yet committed

- Specific waveform or time-stretching algorithms.
- Exact sample voice and polyphony limits.
- Exact mobile interface and gesture assignments.
- Cloud synchronization.
- Community sample sharing.
- Advanced stem separation or sample morphing.

These should be evaluated separately rather than silently included in the first implementation.

---

## Final architectural statement

Beat Bot should not become a collection of instruments that happen to have similar features.

It should become a coherent musical environment in which instruments share powerful underlying capabilities while retaining their own identities and methods of expression.

**The Chopping Block will prove the shared sampling architecture. Every instrument that follows will benefit from it.**
