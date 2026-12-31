# Design

**Goal:** anyone can turn a spare computer running Debian 13 into this home server, by hand or with an AI agent, using a guide and scripts.

**Not goals:** other Linux systems, opening the server to the public internet, managing several servers.

**Must never happen:** erasing a drive without the person typing its name; publishing anyone's personal details or passwords; an agent seeing or choosing a password.

## Decisions
- **Plain shell scripts and one settings file.** Ansible is tidier but is another tool to learn. A ready-made disk image is hard to trust and keep updated.
- **`setup.sh` asks questions and writes `settings.env`.** Numbered steps install each part, and each can be run again safely.
- **Server files live in `files/`,** laid out as on the server, with `@@NAME@@` where a setting goes.
- **Optional parts:** camera, VPN, wall display, cable with Wi-Fi backup, encrypted data drive, laptop features, Telegram, an assistant, websites of your own.
- **Passwords** are typed by the person at a prompt or made on their machine. They never go in `settings.env`.
- **`AGENTS.md`** tells an AI agent what to run, how to check it, when to stop, and which steps belong to the person.
- **`tools/privacy-check.sh`** blocks publishing when it finds personal details.

## Testing
A Debian 13 virtual machine. It can't prove the security chip, a real camera, a Proton account or laptop features; the guide says so.
