# Cubigma Architecture

Cubigma is a single Python package that implements an Enigma-inspired cipher built from
rotating three-dimensional Playfair cubes, plus an optional PNG steganography path.

## System context

A correspondent configures a shared Cubigma machine (key phrase, cube size, rotors, plugboard,
steganography flag), then encrypts or decrypts text. When steganography is enabled, encrypted
chunks are written into or read from a PNG the user supplies.

![System context](diagrams/context.svg)

## Components

Runtime responsibility is split across a small set of modules inside the `cubigma` package:

| Component | Owns |
| --- | --- |
| `cubigma.py` (`Cubigma`) | Machine lifecycle, plugboard/reflector/rotor passes, encrypt/decrypt API, interactive cipher CLI |
| `utils.py` | Config validation, alphabet cuboid construction, rotor/reflector/plugboard generation, trio padding, coordinate transforms, slice rotation |
| `core.py` | PBKDF2 key strengthening and deterministic random helpers used to rebuild the same machine state |
| `steganography.py` | Embedding and extracting symbol chunks in PNG pixel data |
| `encrypt_and_stegano.py` | Splitting/padding a message across five image squares and calling cipher + steganography together |
| `generate_s_box.py` | Standalone experimental S-box generation and differential/linear probing |

![Package components](diagrams/components.svg)

## Dependency direction

Observed import direction:

```text
encrypt_and_stegano.py -> cubigma.py, steganography.py, utils.py
cubigma.py             -> utils.py, core.py
utils.py               -> core.py
steganography.py       -> Pillow only (no dependency on the cipher modules)
generate_s_box.py      -> standalone experiment path; not imported by the cipher CLI
```

Keep new cipher behavior behind `Cubigma` or the helpers that already own that concept. Do not
reach into steganography from `core.py`, and do not reimplement key derivation or cuboid
construction outside `core.py` / `utils.py`.

## Important domain concepts

* **Playfair cube / rotor** -- a `cube_length x cube_length x cube_length` array of symbols. Several
  cubes may be generated; a subset is selected as active rotors.
* **Trio** -- the cipher unit. Messages are padded so their grapheme length is a multiple of
  `LENGTH_OF_TRIO` (3) before encoding.
* **Reflector** -- a symmetric symbol map applied between forward and reverse rotor passes.
* **Plugboard** -- optional pairwise symbol swaps applied around encryption/decryption.
* **Strengthened key + salt** -- `strengthen_key` derives a deterministic machine seed; encrypt
  paths mint a salt that decrypt paths must reuse.
* **Steganography chunks** -- when enabled, the message is noise-padded, split across five squares,
  order-tagged, encrypted, and embedded in a PNG.

## Sources of truth

| Concern | Authority |
| --- | --- |
| Runtime machine settings for interactive runs | `config.json` (validated by `utils._read_and_validate_config`) |
| Symbol alphabet | `characters.txt` |
| Package metadata and install requirements | `setup.py` / `requirements.txt` |
| Cipher and steganography behavior | Source under `cubigma/` and tests under `tests/` |
| Diagram sources | `docs/architecture/diagrams/*.puml` (SVGs are generated) |

The sample config shipped in-repo lives at `cubigma/config.json`. Interactive helpers load
`config.json` from the process working directory by default.

## Constraints visible in code

* `LENGTH_OF_CUBE` must be an integer in `5..11`.
* At least one rotor must be generated; `ROTORS_TO_USE` values must be unique and in range.
* `prepare_machine(...)` must succeed before `encrypt_message` / `decrypt_message`.
* Steganography helpers require a PNG path.
* Regenerating the same machine state for decryption requires the salt produced during encryption.

## Related material

* Feature ticket present in-repo: [`docs/FEAT-01_non-power-of-two-metrics.md`](../FEAT-01_non-power-of-two-metrics.md)
  (describes S-box evaluation work that is not fully present in this tree yet)
* Working notes: [`ToDo.md`](../../ToDo.md)
* Agent operating rules: [`AGENTS.md`](../../AGENTS.md)
