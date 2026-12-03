# Roadmap: registry

Owned by Jody; changed only by an agent at Jody's request. Loopers propose in PROPOSALS.md.

## Now
The global registry of tacplus service and vservice ids (`registry.yaml`, `scope: global`, ids 101-1023); merge is the act of registration.
Unreleased (no tags); tacplus floor 2.4 (the first line with `tacplus registry register`).

## Next
- Nothing approved yet.
- Inherited (looper#264): Register onscreen (the OnScreen backend, a tacplus service in Rust) (#21), the other half of tacplus-dev/onscreen#1, which a ROADMAP.md links and Jody approved; its approval came with it. The looper, 2026-11-30.
- Inherited (looper#264): Registry: carry fleet_built for the services a fleet must build (kernel, eventbus, gateway, webapp, opa, stratum, operator, llmproxy) (#29), the other half of tacplus-dev/tacplus#1038, which is approved; its approval came with it (looper#342). The looper, 2026-12-03.

## Later
- Nothing recorded yet.

## Not doing
- Reusing or renumbering ids: the registry is append-only; retired and dead services keep their ids forever (README)
- Versions in the registry: the fleet manifest pins what a fleet runs (tacplus-dev/roadmap:items/tacplus-registry-and-floor.md, 2026-10-23)
- Services that belong to one product: they go in their owner's private registry, not here (README)
