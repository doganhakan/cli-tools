# cheat - Cheat Sheet CLI

A personal cheat sheet manager for storing and quickly accessing code snippets and commands. Manages entries in YAML format with search, copy-to-clipboard, and interactive add features.


## Requirements

- Bash 4.0+
- `awk` (standard on most Unix systems)
- `xclip` (optional, for clipboard support)

## Installation

```bash
# Make the script executable
chmod +x cheat.sh

# Optional: symlink to PATH
sudo ln -s $(pwd)/cheat.sh /usr/local/bin/cheat

# Optional: Install xclip for clipboard support
sudo apt install xclip  # Debian/Ubuntu
```

## Usage

```bash
cheat <command> [args]
```

### Commands

| Command | Description |
|---------|-------------|
| `search <query>` | Search and list matching entries |
| `copy <query>` | Show and copy matching command to clipboard |
| `add` | Add new entry interactively |
| `list` | List all entries |
| `edit` | Edit cheat file in editor |
| `help` | Show help |

## Examples

### Search for entries
```bash
cheat search Git
cheat search Docker
cheat search Linux
```

### Copy a command
```bash
cheat copy Check disk usage
# If unique match found, copies command to clipboard
```

### Add a new entry
```bash
cheat add
# Prompts for: category, description, command, tags
```

### List all entries
```bash
cheat list
```

### Edit the YAML file
```bash
cheat edit
# Opens in $EDITOR (defaults to vi)
```

## Configuration

### Custom cheat file location
Set the `CHEAT_FILE` environment variable to use a custom location:
```bash
export CHEAT_FILE="$HOME/.config/cheat_sheet.yaml"
```

Default location: `./cheat_sheet.yaml` (same directory as script)

### Custom editor
Set the `EDITOR` environment variable:
```bash
export EDITOR="nano"
```

## YAML Format

Entries are stored in YAML format:

```yaml
- category: Postgres
  description: Create user and database and grant privileges
  command: |
    CREATE USER db_user WITH PASSWORD 'db_user_pass';
    CREATE DATABASE db_name;
    GRANT ALL PRIVILEGES ON DATABASE db_name to db_user;
  tags: [postgres, database, sql, admin]
```

### Fields
- **category** - Broad category (e.g., Maven, Postgres, SSH)
- **description** - Brief description of what the command does
- **command** - The actual command or code snippet (supports multiline with `|`)
- **tags** - Array of tags for searching and organization
