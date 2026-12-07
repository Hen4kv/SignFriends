# SignFriends Gesture Recognition Model

## Overview

This directory contains the configuration and metadata for the **SignFriends gesture recognition system**, which uses **template-based matching with Dynamic Time Warping (DTW)** for real-time hand gesture recognition.

## Model Type

- **Algorithm**: Template Matching + DTW
- **Input**: Hand landmarks (21 points per hand × 2 hands × 3 coordinates = 126 features)
- **Output**: Gesture label + confidence score (0-1)
- **Version**: 2.0.0

## Files

- `gesture_model_config.json` - Complete model configuration and hyperparameters

## Model Architecture

### Pose-Level Matching (60% weight)
- **Method**: Cosine similarity against L2-normalized pose templates
- **Templates**: Averaged 126-dimensional hand pose vectors per gesture
- **Per-label Statistics**: Dynamic thresholding based on per-gesture confidence baselines

### Sequence-Level Matching (40% weight)
- **Method**: Dynamic Time Warping (DTW) on temporal sequences
- **Sequence Length**: 20 consecutive frames
- **Context**: Captures hand motion patterns for disambiguation

### Final Score
```
final_score = 0.60 × pose_similarity + 0.40 × dtw_similarity
```

## Gesture Classes (25 total)

### Angka Series (10 gestures)
- angka 1, angka 2, angka 3, angka 4, angka 5
- angka 6, angka 7, angka 8, angka 9, angka 10

### Indonesian Sign Language (15 gestures)
- **Pronouns**: kamu, saya
- **Relations**: teman, sayang
- **Actions**: jalan, pergi, makan, minum, minum
- **People**: ibu, ayah, guru
- **Objects**: buku, nama, uang, kopi

## Template Storage

### Extraction Process
- **Source**: Asset videos (25 MP4 files in `assets/videos/`)
- **Output**: Two JSON files in application documents directory
  - `pose_templates.json` - 126-dim average pose per gesture
  - `templates.json` - 20-frame sequences per gesture

### Extraction Config
- **Pose templates**: 15 samples per video
- **Sequence templates**: 16 samples per video
- **Mirrored variants**: Both original and horizontally-flipped poses included

## Runtime Configuration

### Bootstrap
- **Trigger**: Automatically on app startup if templates missing
- **Blocking**: Non-blocking (runs in background via `unawaited()`)
- **Location**: `GestureDatasetService.bootstrapFromVideos()`

### Detection
- **Confidence threshold**: 0.58 (high quality) / 0.55 (low quality)
- **Stability**: Requires 3 consecutive frames with same gesture label
- **Real-time FPS**: 30 FPS camera processing
- **Latency**: 50-100ms per frame

## Performance

| Metric | Value |
|--------|-------|
| Expected Accuracy | 70-90% |
| Inference Latency | 50-100ms |
| Memory Footprint | 5-10 MB |
| Real-time FPS | 30 |

## Implementation Files

### Core Model
- `lib/services/gesture_recognition_model.dart` - Model inference logic
- `lib/services/gesture_dataset_service.dart` - Template extraction & bootstrap
- `lib/helpers/template_extractor.dart` - Video-to-template conversion

### Integration
- `lib/screens/detection_screen.dart` - Real-time detection pipeline
- `lib/screens/splash_screen.dart` - Bootstrap initialization

## Data Flow

```
Video Assets (MP4)
    ↓
VideoThumbnail (frame extraction)
    ↓
hand_landmarker (pose detection)
    ↓
Feature Vector (126-dim)
    ↓
L2 Normalization
    ↓
Template Storage (JSON)
    ↓
Real-time Detection:
  - Pose Matching (cosine similarity)
  - Sequence Matching (DTW)
  - Score Aggregation
  - Stability Filtering
    ↓
Gesture Label + Confidence
```

## Quality Metrics

### Template Validation
- Min templates per gesture: 1
- Pose dimension: 126
- Sequences per gesture: 15+
- Frame dimension per sequence: 126

### Detection Validation
- Score range: [0.0, 1.0]
- Top candidates tracked: 3
- Min score for reporting: 0.35

## Version History

### v2.0.0 (Current)
- Added DTW sequence matching
- Weighted score combination (60% pose + 40% sequence)
- Per-label confidence statistics
- Enhanced stability filtering

### v1.0.0
- Initial template matching implementation
- Cosine similarity only
- Basic confidence thresholding

## Dependencies

- **hand_landmarker** (2.2.0) - Hand pose detection
- **video_player** - Video playback
- **video_thumbnail** - Frame extraction
- **image** - Image processing (RGB↔YUV)
- **path_provider** - File storage access

## Deployment

### Supported Platforms
- Android API 31+

### Supported Architectures
- arm64-v8a (primary)
- armeabi-v7a (secondary)

### Device Tested
- Samsung Galaxy A55 (SM-A556E)

## Future Improvements

1. Multi-hand gesture recognition
2. Gesture sequence/phrase detection
3. Confidence calibration per gesture class
4. Lightweight model export for offline deployment
5. Transfer learning support
