# Third-Party SDK List

Last updated: 2026-12-29

## Overview

To provide a complete user experience, Luminous uses the following third-party SDKs. This list is published in accordance with applicable regulations.

## SDK List

### 1. Flutter Framework

- **Provider**: Google LLC
- **Purpose**: Application framework providing cross-platform UI rendering
- **Data Collected**: Device model, OS version (for app operation)
- **Privacy Policy**: https://flutter.dev/security

### 2. Sentry SDK

- **Provider**: Functional Software, Inc. (Sentry)
- **Purpose**: Crash monitoring and error tracking
- **Data Collected**: Device model, OS version, app crash logs, IP address
- **Privacy Policy**: https://sentry.io/privacy/

### 3. Dio (HTTP Client)

- **Provider**: Dart open-source community
- **Purpose**: Network request handling
- **Data Collected**: Does not actively collect personal information (serves as a network communication library)

### 4. flutter_local_notifications

- **Provider**: Dart open-source community
- **Purpose**: Local notifications and medication reminder push
- **Data Collected**: Does not actively collect personal information (only invokes system notification APIs)

### 5. mobile_scanner

- **Provider**: Dart open-source community
- **Purpose**: Medicine barcode scanning
- **Data Collected**: Camera feed (only processed when the user actively scans; not stored or uploaded)

### 6. share_plus

- **Provider**: Dart open-source community
- **Purpose**: Sharing clinic summary PDFs and other content to other apps
- **Data Collected**: Does not actively collect personal information

### 7. paddle_ocr_native

- **Provider**: PaddlePaddle Open Source Community (Baidu)
- **Purpose**: OCR text recognition (for medicine package identification, based on PP-OCRv6 / ONNX Runtime)
- **Data Collected**: Text content from images (processed locally only when the user actively uses the feature; not uploaded to servers)
- **License**: Apache License 2.0

## Update Notes

This list will be updated as application dependencies change. If you find any omissions or have questions, please contact us via "Help & Support" in the App.
