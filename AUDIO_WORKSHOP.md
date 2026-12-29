# Audio Workshop — adaptive work area and feasibility prototype

**Status:** Prototype design, not production UI  
**Branch:** `gpt6/audio-workshop-feasibility-2026-12-29`  
**Production impact:** None. The live `index.html` is intentionally unchanged.

## Product decision: one adaptive work area

The existing Editable Grid drawer is currently a dedicated grid surface. The proposed direction is to evolve that area into a **multi-purpose work area**. It should display the tool relevant to the task currently being performed, rather than reserving the entire area for the grid at all times.

The grid remains available; it becomes one mode among several. When a musician is editing a waveform, separating stems, or changing detailed settings, the grid can yield the space to that task. The user should not have to look at an irrelevant grid while doing something unrelated.

## Work-area modes

Initial modes:

1. **Grid** — existing step-sequencer editing, preserved as a first-class mode.
2. **Loops** — expand the selected loop into a detailed editing workspace: inspect its contents and length, navigate sections, adjust repetitions and timing, and edit loop-level structure without being constrained to the compact grid view.
3. **Arrangement** — organize loops and other musical parts into a song timeline; control their order, placement, duration and transitions.
4. **Waveform** — inspect audio; set start/end; split and create regions; audition; apply fades, gain and reverse as non-destructive operations.
5. **Stems** — choose and run an available separation model; show every output that model actually produces (for example drums, bass, vocals, guitar, piano and other); audition, solo/mute and promote selected stems to tracks.
6. **Settings** — contextual controls for the active instrument, editor, separation model, audio quality, storage and performance.
7. **Future modes** — additional instrument and workflow tools can use the same work area without requiring a new permanent screen or forcing all controls to coexist.

The list is extensible. It is not a promise that every mode ships in the first prototype.

## Interaction principles

- **One work area, one active task.** The selected mode replaces the Grid surface completely. Do not use a dropdown/overlay that leaves the Grid visible underneath. Avoid displaying grid controls in Loops, Arrangement, Waveform or Stems mode unless they are directly relevant.
- **Fast mode switching.** A compact mode switcher should make Grid, Waveform, Stems and Settings discoverable without hiding the main performance controls.
- **Preserve context.** Switching modes must not discard the current loop, selected audio, edit region, separation result or unsaved work.
- **Clear active context.** Show which loop, sample, track or source file the work area is acting on.
- **Reversible editing.** Waveform edits are instructions/regions referencing immutable source audio. Stem outputs are derived assets linked to the original source. Never silently overwrite the source.
- **Mobile-first.** The work area must be usable in portrait on a phone. Avoid a desktop-style toolbar crammed into a narrow viewport. Secondary controls may be grouped or progressively disclosed.
- **Performance continuity.** Opening a work-area mode must not stop playback or recording unless the task explicitly requires it. Destructive or resource-heavy operations should explain their effect.
- **Honest capability display.** Show only operations supported by the selected source/model/device. Do not invent unlimited separation quality or a fixed four-stem ceiling.

## Layout concept

The work area is a persistent region with:
- a compact header identifying the active mode and selected source/context;
- a mode switcher;
- one full-size, mode-specific content surface that replaces the previous mode;
- contextual actions and status;
- a predictable way to return to Grid.

The main performance controls and navigation remain separate from the adaptive work area. This is not an additional drawer layered over the grid: Grid itself yields its space to the selected tool. Changing modes must not alter the underlying musical data or discard unsaved work.

## Prototype scope

The isolated prototype should demonstrate:
- switching between Grid, Loops, Arrangement, Waveform, Stems and Settings surfaces;
- full replacement of the active surface (no visible Grid underneath non-Grid modes);
- a basic waveform display with non-destructive region selection and split/trim metadata;
- model-independent rendering of separation outputs, including six outputs when provided;
- clear source/derived-asset relationships;
- preserving mode state and selected source when moving between modes;
- responsive portrait layout and keyboard/mouse fallback for desktop checks.

Actual on-device separation is a separate technical validation gate. A static UI demonstration must not be represented as proof that model execution, offline persistence or iPhone performance works.

## Acceptance criteria

- Grid remains functional and accessible as a mode.
- Loops and Arrangement are first-class workspace modes, not secondary overlays.
- Non-Grid modes fully replace the Grid surface; no grid remains visible underneath.
- Switching modes does not clear or mutate musical data.
- Waveform region edits do not modify the original audio bytes.
- Stem UI enumerates all outputs supplied by a model, with no hard-coded four-stem product cap.
- Missing model/device capabilities are clearly explained rather than hidden.
- Mode switching and core editing controls fit and remain operable at phone portrait widths.
- No production app or deployment settings are changed by this prototype.

## Out of scope

- Replacing the live grid or production app.
- Merging or deploying this prototype.
- Uploading user audio to a cloud service.
- Changing existing sample, recording, mixer or export behavior.
- Committing model weights to the application repository before size, licensing, caching and delivery strategy are validated.
- Treating an attractive mock interface as evidence of real audio processing.

## Founder direction

On 2026-12-29, the founder clarified that the area currently assigned exclusively to the grid should be a full-replacement, multi-purpose workspace. In addition to Grid, Waveform, Stems and Settings, it must include detailed Loops and Arrangement modes. The selected tool replaces the Grid entirely; it must not drop down as an overlay while the Grid remains visible underneath. This document records that direction for the isolated feasibility work.
