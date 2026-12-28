# BeatBot Retroactive Editing and Automation Contract

## Purpose

BeatBot must preserve a musician's recorded performance independently from the instrument, tone, mix, and automation choices used to render it. A recording is a source performance, not a permanently baked sound.

This document records the compatibility contract for the current implementation and the direction for future schema migrations.

## Current compatible model

A synthesized or drum track contains:

```js
{
  id: "track-id",
  type: "events",                 // omitted for legacy synthesized tracks
  events: [
    { kind: "on",  id, t, freq },
    { kind: "off", id, t },
    { kind: "hit", padIdx, t }
  ],
  instrument: "piano",            // playback/render choice
  preset: 0,                       // playback/render choice
  muted: false,
  volume: 1,
  pan: 0,
  eq: { low: 0, mid: 0, high: 0 },
  auto: {                            // optional mix automation
    loop: { volume: [], pan: [], low: [], mid: [], high: [] },
    song: { volume: [], pan: [], low: [], mid: [], high: [] }
  }
}
```

The `events` array is the performance source. Changing `instrument` or `preset` must not rewrite, delete, quantize, or replace those events. Existing playback and export paths read the current track playback choice when they render events, which allows a recorded performance to be auditioned with another compatible instrument or preset.

The current integrated UI exposes this behavior through the selected-loop sound controls: the user can select a recorded loop, choose an instrument family or preset, and persist the new playback choice while retaining the original performance events.

Audio tracks are different. A microphone take or imported audio clip remains an audio asset and can be edited non-destructively through placement, gain, pan, EQ, automation, trimming/region metadata, and related render parameters. It is not silently treated as synthesized event data.

## Target schema direction

As the application is modularized, the flattened fields should migrate toward an explicit separation:

```js
{
  id: "track-id",
  performance: {
    schema: 1,
    kind: "events",
    events: [ ... ],
    timing: { bpm: 120, durationMs: 4000 }
  },
  render: {
    instrument: "piano",
    preset: 0,
    mapping: { /* drum/sample mapping when applicable */ }
  },
  mix: {
    volume: 1,
    pan: 0,
    eq: { low: 0, mid: 0, high: 0 }
  },
  automation: {
    schema: 1,
    loop: { volume: [], pan: [], low: [], mid: [], high: [] },
    song: { volume: [], pan: [], low: [], mid: [], high: [] }
  }
}
```

The migration must remain backward compatible. Legacy `events`, `instrument`, `preset`, `volume`, `pan`, `eq`, and `auto` fields must continue to load. New code should normalize legacy tracks at load time and write both compatibility aliases and the versioned fields until all existing project data has migrated safely.

## Automation relationship

Automation is another performance layer, but it acts on render/mix parameters rather than changing the source performance. Each automation point is:

```js
{ t: 1.25, v: 0.72 }
```

Automation lanes are attached to a stable loop or track ID and have an explicit timeline:

- `loop`: repeats with the loop cycle
- `song`: follows the arranged song timeline

This means a producer can change the instrument or preset without losing the fader performance, and can rewrite a fader pass without altering the notes or drum hits.

The current Off/Read/Write implementation uses this model already. Off uses static values; Read evaluates saved lanes during playback; Write records a new range and replaces only the written time range. Offline export schedules the same lanes onto the render graph.

## Acceptance requirements

1. Changing a synthesized track's instrument or preset leaves its event count and event timestamps unchanged.
2. Reloading a saved project preserves the selected playback choice and the original events.
3. Export uses the selected playback choice without mutating the source events.
4. Changing a drum kit or pad mapping does not delete the uploaded sample asset.
5. Deleting a sample that is referenced by a kit or track is blocked or clearly warns the user.
6. Volume, pan, and EQ automation survive save/reload and apply in both live playback and WAV/MP3 export.
7. Rewriting one automation range does not erase points outside that range.
8. Loop automation repeats per loop cycle; song automation follows the section arrangement.
9. A legacy project without `performance`, `render`, or `automation` objects remains playable.
10. Backup and restore preserve source events, playback choices, uploaded samples, kit mappings, and automation lanes.

## Implementation order

1. Preserve the current event-plus-playback behavior and add regression checks.
2. Complete the shared Samples library and pad/kit assignment workflow.
3. Normalize legacy tracks behind accessors and introduce the versioned `performance`/`render`/`mix` shape incrementally.
4. Expand retroactive editing to note/pad editing and additional playback parameters.
5. Expand automation beyond mixer parameters only after the stable parameter-lane contract is verified.
