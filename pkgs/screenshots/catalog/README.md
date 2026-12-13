# Screenshot catalog (YAML)

Declarative page list for the host generator and the device e2e harness.

## Layout

- `index.yaml` — group file order (review order)
- `<group>.yaml` — targets for that group

## Target fields

| Field | Required | Notes |
|-------|----------|--------|
| `id` | yes | Stable page id (file name) |
| `route` | yes | go_router location |
| `auth` | yes | `signedIn` \| `signedOut` |
| `note` | no | Manifest description |
| `expectVisible` | no | Substrings that must appear before capture |
| `settleMs` | no | Default 100 |
| `frames` | no | Default 8 |

`prepare` taps / provider drives stay in Dart (`lib/src/application/prepare_registry.dart`). Route id remaps for simulated data stay in the host generator.
