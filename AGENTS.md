# AGENTS.md

Cubigma is an experimental Python cipher library: rotating 3D Playfair cubes (Enigma-inspired),
with optional PNG steganography.

Domain ownership, dependency direction, and sources of truth are described in
`docs/architecture/README.md`. Read that before introducing dependencies between modules or new
parallel representations of rotors, keys, or steganography chunks.

## Commands

Requires [uv](https://docs.astral.sh/uv/) and Python `>=3.13`.

| Task | Command |
| --- | --- |
| Install deps | `make install` (`uv sync --group dev`) |
| Test + coverage summary | `make test` |
| HTML coverage | `make coverage-html` |
| Lint | `make lint` (`ruff check` + `mypy`) |
| Format | `make format` (`ruff format`) |
| Generate architecture diagrams | `make diagrams` |

CI (`.github/workflows/python-app.yml`) installs with `make install` then runs `make test`. Prefer
the `make` targets above rather than inventing `xcodebuild` or other unrelated project commands.

## Repository map

* `cubigma/` -- library and interactive entrypoints
* `tests/` -- `unittest` suite (heavy use of mocks around helpers)
* `docs/architecture/` -- architecture prose and diagram sources
* `docs/FEAT-*` -- feature tickets when present
* `assets/` -- README imagery
* `ToDo.md` -- informal backlog; not a source of truth for current behavior

## Architecture rules

Dependency direction to preserve:

```text
encrypt_and_stegano.py -> cubigma.py / steganography.py / utils.py
cubigma.py             -> utils.py / core.py
utils.py               -> core.py
steganography.py       -> Pillow only
generate_s_box.py      -> standalone experiment; do not wire it into the cipher path casually
```

Responsibility ownership:

* `Cubigma` owns machine lifecycle and encrypt/decrypt orchestration.
* `core.py` owns key strengthening and deterministic randomness used to rebuild machine state.
* `utils.py` owns config validation, cuboid/rotor/reflector/plugboard construction, trio
  preparation, and coordinate transforms.
* `steganography.py` owns PNG embed/extract details.
* `encrypt_and_stegano.py` owns splitting a message across image squares and calling both paths.

## Sources of truth

* Interactive runtime settings: `config.json` (sample at `cubigma/config.json`). Helpers default to
  the process working directory, not the package directory.
* Symbol alphabet: `characters.txt` (sample at `cubigma/characters.txt`).
* Behavior: `cubigma/` source and `tests/`. Do not treat README historical wording, `ToDo.md`, or
  unfinished feature tickets as stronger than the code.
* Diagrams: edit `docs/architecture/diagrams/*.puml`, then `make diagrams`. Do not hand-edit SVGs.

## Invariants

* Call `prepare_machine(...)` before encrypt/decrypt APIs.
* Cipher unit is a **trio** (`LENGTH_OF_TRIO = 3`), not a quartet.
* `LENGTH_OF_CUBE` must be in `5..11`; `ROTORS_TO_USE` entries must be unique and in range.
* Decryption needs the salt produced during encryption (interactive cipher flow prepends it).
* Steganography paths expect PNG input.
* Keep encrypt/decrypt deterministic for a given strengthened key, salt, and settings: prefer the
  deterministic helpers in `core.py` for machine reconstruction paths.

## Implementation notes

* Line length is 120 (`[tool.ruff]` in `pyproject.toml`).
* Public package imports use the `cubigma.*` form. Commented alternate local imports exist for
  manual debugging; do not "clean those up" without checking call/test impact.
* `cubigma/sbox.json` is a large generated artifact from the experimental S-box path; do not treat
  it as required runtime input for `Cubigma`.
* `docs/FEAT-01_non-power-of-two-metrics.md` describes evaluation work that does not fully match
  the current tree (it references paths that are not present). Reconcile against the repo before
  implementing it literally.

## Before simplifying surprising code

When existing code looks unnecessarily complicated or inconsistent:

1. inspect callers, tests, and adjacent implementations
2. check `docs/architecture/README.md` and this file
3. inspect relevant Git history when the reason is still unclear
4. look for compatibility, migration, or cryptographic round-trip constraints

Do not simplify surprising code merely because a locally cleaner implementation exists.

## Architecture-sensitive changes

Treat these as deliberate design decisions, not drive-by edits:

* changing trio width, cube sizing rules, or salt handling
* introducing a new module layer or reversing the dependency direction above
* moving key derivation, rotor construction, or steganography ownership
* promoting `generate_s_box.py` into the main cipher path
* changing config schema keys consumed by `_read_and_validate_config`
