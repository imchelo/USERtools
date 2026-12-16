# USERtools

A collection of bioinformatics tools, scripts and workflows developed for bacterial and microbial genomics.

The repository provides practical solutions for microbial genome analysis, with a focus on reproducibility, portability and ease of use. Software dependencies are packaged in Apptainer/Singularity containers to facilitate installation and execution across different Linux environments, including HPC systems.

## Repository structure

```text
USERtools/
├── CONTAINERS/
│   ├── Definitions/
│   └── Images/
├── Documentation/
└── Tools/
    └── Wrapper_scripts/
```

- **CONTAINERS/Definitions/** – Apptainer definition files used to build the containers.
- **CONTAINERS/Images/** – Container images required by the tools.
- **Documentation/** – Additional documentation and usage instructions.
- **Tools/** – Wrapper scripts and associated tools.

## Requirements

- Linux operating system.
- Apptainer or Singularity.
- Git.

## Installation

Clone the repository:

```bash
git clone https://github.com/USER/USERtools.git
cd USERtools
```

Download the required container images:

```bash
bash install_containers.sh
```

See the installation documentation for further details.

## Usage

Each tool is accompanied by a wrapper script that handles container execution and passes command-line arguments to the underlying software.

See the individual tool documentation for usage instructions and examples.

## Reproducibility

Container definition files, version information and SHA256 checksums are provided to facilitate reproducibility and tracking of software environments.

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.

## Contributions and feedback

Suggestions, bug reports and contributions are welcome through the GitHub issue tracker.
