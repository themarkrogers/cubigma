![Logo](assets/scrambled_cube.jpg)

<!--- BADGES: START --->

[![GitHub license](https://img.shields.io/badge/License-AGPLv3-blue.svg)][#license-gh-package]
[![Unit Tests](https://github.com/themarkrogers/cubigma/actions/workflows/python-app.yml/badge.svg)][#unit-tests]
[![Project Status](http://opensource.box.com/badges/inactive.svg)](http://opensource.box.com/badges)

[#license-gh-package]: https://www.gnu.org/licenses/agpl-3.0.en.html#license-text
[#unit-tests]: https://github.com/themarkrogers/cubigma/actions/workflows/python-app.yml

<!--- BADGES: END --->

# Cubigma

Cubigma is a Python library and interactive scripts that encrypt and decrypt messages with a
3D Playfair-cube cipher inspired by Enigma, optionally hiding the ciphertext in a PNG image.

You are in the right place if you want to:

* experiment with a rotor-style cipher whose "rotors" are rotating symbol cubes
* share a key phrase and machine settings (`config.json`) with a recipient
* optionally embed the encrypted payload in a PNG instead of sending ciphertext as text

## Run it

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
pip install -e .
```

Copy `cubigma/config.json` to `config.json` in your working directory, point `Cubigma` at
`cubigma/characters.txt`, then call `prepare_machine(...)` before `encrypt_message` /
`decrypt_message`. Interactive entrypoints live in `cubigma/cubigma.py` (cipher only) and
`cubigma/encrypt_and_stegano.py` (cipher + PNG steganography).

Shared settings that both parties must agree on:

* key phrase (at least one symbol; symbols and emoji are allowed)
* cube edge length `5..11` (`LENGTH_OF_CUBE`)
* how many rotors to generate and which indices to use
* plugboard pairs (optional)
* whether steganography is also enabled

Developer checks:

```bash
make test
make lint
```

## How it works

Each rotor is an `N x N x N` Playfair cube of symbols. Messages are prepared into **trios**, run
through selected rotors, a reflector, and the rotors again in reverse, with deterministic slice
rotation between steps. A plugboard can swap symbols around the pass. The steganography path
noise-pads the message, splits it across five squares, encrypts each chunk, and embeds those
chunks in a PNG.

Module boundaries, sources of truth, and constraints are described in
[docs/architecture/README.md](docs/architecture/README.md).

## Documentation

* [Architecture](docs/architecture/README.md)
* [AGENTS.md](AGENTS.md) -- notes for coding agents working in this repository
* [ToDo.md](ToDo.md) -- working notes and ideas

## License

[AGPL-3.0-or-later](LICENSE)
