# unav-run

Runtime entrypoints for UNav self-serve mapping and localization experiments.

## Dependency Management

This repository uses Poetry for Python dependency management:

```bash
poetry install
```

The checked-in files are:

- `pyproject.toml`: direct Python dependencies used by the mapping runners and helper tools.
- `poetry.lock`: locked transitive dependency versions for reproducible installs.
- `unav-mapper/environment.yml`: Docker/Conda environment used by the existing mapper container.

The runner scripts import the UNav core package. Until the mapping-only package is split out, install UNav core into the Poetry environment without pulling its extra dependency graph:

```bash
poetry run pip install --no-deps git+https://github.com/ai4ce/unav.git
```

For GPU hosts, verify that the NVIDIA driver and CUDA runtime are compatible with the locked PyTorch/CUDA wheels before running mapping.

## Common Commands

```bash
poetry run python run_mapper_stage35.py <data_temp_root> <data_final_root> <feature_model> <place> <building> <floor>
```

The Docker path remains available from `unav-mapper/` for full pipeline runs that use `stella_vslam_dense`.
