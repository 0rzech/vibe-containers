# Vibe Containers

This project provides a containerized environment for running [ATC](https://lampepfl.github.io/atc/) open source coding agent CLI.
It includes a `Containerfile` and helper scripts to build and run containers with proper user permissions and a bit better security settings.

## Features

- **A Bit More Secure Container**: Runs with dropped capabilities and no new privileges.
- **User Namespace Isolation**: Uses `--userns keep-id` for proper file permissions.
- **Persistent Configuration**: Mounts the vibe configuration directory.
- **Current Directory Access**: Mounts the current working directory.

## Files

- `Containerfile`: Dockerfile that builds a Fedora-based image with ATC installed and a few CLI binaries.
- `build`: Script to build the container image with proper user/group arguments.
- `bin/vibe-container`: Script to run the ATC container.
- `bin/vibe-ide-container`: Script to run the ATC container with compatible editor or IDE.

## Prerequisites

- [Podman](https://podman.io) installed.
- Proper user permissions to run containers.
- At least [Bash](https://www.gnu.org/software/bash/) version 4.
  [MacOS](https://www.apple.com/pl/os/macos/) comes with Bash 3, but users can install an up-to-date version themselves.

## Usage

### Add `bin` Directory to Your `PATH`

To use the container scripts conveniently, configure your shell to include `bin` directory in your `PATH` environment variable.
Example for [POSIX](https://posix.opengroup.org)-compliant shells:

```bash
export PATH="${PATH}:/path/to/vibe-containers/bin"
```

### Build the Container

With the latest version of ATC:

```bash
cd /path/to/vibe-containers
./build
```

This will create a container image tagged as `vibe-sandbox` with your current user's UID and GID.

### Run ATC

```bash
vibe-container
```

This launches an interactive container with ATC running in your current directory.

You can also specify a custom entrypoint, for example:

```bash
ENTRYPOINT=ls vibe-container -ahlZ
```
### Run ATC with compatible editor or IDE

```bash
vibe-ide-container
```

This launches an interactive container with ATC running in your current directory.

This script is for use with editors and IDEs that support ATC JSONL, such as editors with [ATC extension](https://marketplace.visualstudio.com/items?itemName=noti0na1.atc-vscode) installed.

You can also specify a custom entrypoint, for example:

```bash
ENTRYPOINT=ls vibe-ide-container -ahlZ
```


### Working Directory Validation

The scripts validate the working directory against absolute path prefixes defined in `${XDG_CONFIG_HOME}/vibe-containers/work-dir-prefix.list` file on [Linux](https://www.kernel.org) distributions and `${HOME}/.config/vibe-containers/work-dir-prefix.list` file on other systems or when `XDG_CONFIG_HOME` is not set.

If the file exists, the working directory must start with one of the prefixes listed in the file, one per line.
If the file is empty, the working directory will not match any prefix, and thus the scripts will refuse to start the container.

Example:

```bash
mkdir -p '~/.config/vibe-containers'
echo '/home/user/projects' > '~/.config/vibe-containers/work-dir-prefix.list'
```

This ensures containers only run in approved directories.

It is recommended to maintain the prefix list because the scripts will recursively change the working directory's [SELinux](https://github.com/SELinuxProject/selinux) context to grant access to Podman containers.

### Custom Binaries via Drop-ins

You can add custom binaries to the container by placing them in the `${XDG_CONFIG_HOME}/vibe-containers/drop-ins/bin` directory (or `${HOME}/.config/vibe-containers/drop-ins/bin` if `XDG_CONFIG_HOME` is not set).

If this directory exists, it will be mounted as `/usr/local/bin` inside the container with read-only access.
This allows you to extend the container's functionality without rebuilding the image.

Example:

```bash
mkdir -p '~/.config/vibe-containers/drop-ins/bin'
cp /path/to/custom-binary ~/.config/vibe-containers/drop-ins/bin/
```

### Environment Variables

- `ENTRYPOINT`: Entrypoint executable.
  Defaults to `atc` for `vibe-container` and `["atc", "--ide"]` for `vibe-ide-container`.

## How it Works

The working directory inside containers will be the same as the host's working directory (`.`) from which the containers are run.
The containers assume rootless Podman with a non-root user inside.
This is why host UID and GID are the same inside containers.

## Limitations

- Currently, Vibe Containers narrow the filesystem access only.
- Your project directory, as well as ATC configuration and OAUTH/API key, will be writable inside containers.
- The agent can only run binaries that are accessible inside containers, which in this case means no SDKs.
- Containers ["don't contain as well as virtualization; they don't contain as well as separate systems"](https://www.youtube.com/watch?v=a9lE9Urr6AQ&t=806s).

## Security Features

- All capabilities dropped (`--cap-drop all`).
- No new privileges (`--security-opt no-new-privileges`).
- User namespace isolation (`--userns keep-id`).
- Root password disabled and account expired.

## License

    Vibe Containers
    Copyright (C) 2026  Piotr Orzechowski

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, version 3 of the License.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
