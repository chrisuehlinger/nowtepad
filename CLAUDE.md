# Nowtepad

An iPad-only app for taking annotated photo notes using Apple Pencil and the back camera. The name is a combination of "now" and "notepad".

## Project Overview

**Target:** iPadOS 17.0+, iPad only (no iPhone), Apple Pencil required for note-taking
**Frameworks:** SwiftUI, PencilKit, AVFoundation, UIKit
**Storage:** iCloud Drive (with local fallback)
**Language:** Swift

## Core Concept

A "Nowtepad" is a named collection of "Nowtes" (annotated photos). The user flow:
1. Open the app to the **Management View** — a list of all Nowtepads
2. Select a Nowtepad to see its Nowtes in a **Detail View** (vertical scroll)
3. Tap the "record" button to enter the **Capture View** — fullscreen back camera
4. When Apple Pencil touches the screen, a photo is captured and the user annotates the still image
5. Checkmark saves the annotated image as a Nowte; X discards and returns to camera
6. Back button returns to the previous screen

## Architecture

### Directory Structure
```
Nowtepad/
  NowtepadApp.swift          # @main entry point
  Models/
    NowtepadModel.swift       # Nowtepad and Nowte data models (Codable)
  Storage/
    NowtepadStore.swift       # iCloud Drive persistence (ObservableObject)
  Camera/
    CameraManager.swift       # AVCaptureSession management
    CameraPreviewView.swift   # UIViewRepresentable camera preview
    PencilTouchOverlay.swift  # Apple Pencil touch detection
  Capture/
    CaptureView.swift         # Orchestrates camera + annotation flow
  Annotation/
    AnnotationView.swift      # PencilKit canvas over captured image (exists)
  Views/
    ManagementView.swift      # Home screen — list of Nowtepads
    NowtepadDetailView.swift  # Browse Nowtes in a Nowtepad
    NowteFullscreenView.swift # Fullscreen Nowte viewer with zoom
  Utilities/
    ImageMerger.swift         # Merge UIImage + PKDrawing
```

### Data Storage (iCloud Drive)
```
<iCloud Container>/Nowtepads/
  <nowtepad-uuid>/
    manifest.json              # NowtepadModel + [NowteModel] metadata
    images/
      <nowte-uuid>.jpg         # Merged annotated photo
```

### Key Design Decisions
- **Apple Pencil only:** `PKCanvasView.drawingPolicy = .pencilOnly`, touch detection filters for `.pencil` type
- **Photo capture trigger:** Apple Pencil contact with screen triggers `AVCapturePhotoOutput.capturePhoto()`
- **Image merging:** `UIGraphicsImageRenderer` draws the photo then renders `PKDrawing` on top
- **Navigation:** `NavigationStack` with programmatic navigation via `NavigationPath`
- **State management:** `NowtepadStore` as `@EnvironmentObject` injected at the app root

## Task Tracking

This project uses `beads` (`bd`) for issue tracking. Run `bd prime` at the start of each session.

```bash
bd ready              # Find available work (unblocked tasks)
bd show <id>          # View full issue details and requirements
bd update <id> --status in_progress  # Claim a task before starting
bd close <id>         # Mark task complete when done
bd sync --from-main   # Sync beads state before committing
```

### Execution Order (dependency chain)

**Phase 1 — Foundation (no blockers, work in parallel):**
- `nowtepad-otf` — Create Xcode project
- `nowtepad-8b3` — Define data models
- `nowtepad-m6i` — Camera preview view

**Phase 2 — Core services:**
- `nowtepad-084` — iCloud Drive storage manager (needs models)
- `nowtepad-72d` — Apple Pencil touch detection (needs camera)

**Phase 3 — Views (need storage):**
- `nowtepad-cwh` — Annotation/capture flow UI (needs storage + pencil detection)
- `nowtepad-8et` — Management view (needs storage)
- `nowtepad-l9r` — Nowtepad detail view (needs storage)

**Phase 4 — Refinement:**
- `nowtepad-41v` — Image merging (needs annotation UI)
- `nowtepad-7n3` — Fullscreen Nowte viewer (needs detail view)

**Phase 5 — Integration:**
- `nowtepad-8r0` — Wire up navigation (needs all views)

**Phase 6 — Testing:**
- `nowtepad-iig` — Unit tests (needs storage)
- `nowtepad-1vw` — UI tests (needs navigation wiring)

## Conventions

- Use SwiftUI and modern Swift concurrency (async/await) where appropriate
- Use SF Symbols for all icons
- Support both landscape and portrait orientations
- Use accessibility identifiers on key UI elements for testability
- JPEG compression quality: 0.85 for saved Nowtes
- Default Nowtepad name format: `"MMM d, yyyy h:mm a"` (e.g., "Jan 15, 2025 3:30 PM")
- Prefer `.fullScreenCover` for the capture view and fullscreen image viewer

## Session Workflow

1. Run `bd prime` to load beads context
2. Run `bd ready` to find available work
3. Pick a task, run `bd update <id> --status in_progress`
4. Implement the task following its description in `bd show <id>`
5. Run `bd close <id>` when done
6. Before ending session: `bd sync --from-main`, commit, and push
