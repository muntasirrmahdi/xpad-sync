# Contributing to xpad-sync

Thank you for your interest in improving xpad-sync.

## How to Contribute

1. **Report Bugs**: Open an issue using the Bug Report template.
2. **Suggest Features**: Open an issue using the Feature Request template.
3. **Pull Requests**:
   - Fork the repository.
   - Create a new branch for your feature or fix.
   - Keep changes focused and minimal.
   - Run the test suite before submitting.
   - Open a PR with a clear description.

## Code Standards

- CLI: Bash 4+, single-file script in `src/`.
- Use `set -euo pipefail` for robustness.
- All functions must use `local` for variable scoping.
- Use `[[ ]]` for conditionals, not `[ ]`.
- No external dependencies beyond POSIX tools, SSH, and tar.
- Test any new behavior with a sandbox test in `tests/`.
