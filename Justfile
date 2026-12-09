set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

default:
        @just --list

# Run the automated installer.
install:
        @bash "{{justfile_directory()}}/scripts/install.sh"

# Run the interactive setup selector.
setup:
        @bash "{{justfile_directory()}}/scripts/setup.sh"

# Run the docs site in dev mode.
docs-dev:
        @cd "{{justfile_directory()}}/docs" && pnpm install && pnpm docs:dev

# Build the docs site for production.
docs-build:
        @cd "{{justfile_directory()}}/docs" && pnpm install && pnpm docs:build

# Preview the built docs site locally.
docs-serve:
        @cd "{{justfile_directory()}}/docs" && pnpm docs:preview

# Format Biome-supported files.
format-biome:
    biome format --write .

# Format shell scripts.
format-shell:
        fd -e sh -e bash -e zsh \
                -X shfmt -w

# Format the whole repository.
format: format-biome format-shell
