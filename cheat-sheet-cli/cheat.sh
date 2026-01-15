#!/usr/bin/bash

# cheat - Personal cheat sheet manager
# Manages code snippets in YAML format with search and add features

set -e

SCRIPT_DIR="$(dirname $([ -L $0 ] && readlink -f $0 || echo $0))"
source "$SCRIPT_DIR/../lib/commons.sh"

CHEAT_FILE="${CHEAT_FILE:-$SCRIPT_DIR/cheat_sheet.example.yaml}"

parse_yaml() {
    local file="$1"
    awk '
    BEGIN {
        entry_idx = -1
        in_multiline = 0
    }
    /^- category:/ {
        if (entry_idx >= 0) {
            print entry_idx "|" category "|" description "|" tags "|" command
        }
        entry_idx++
        category = description = command = tags = ""
        sub(/^- category: */, "")
        category = $0
        in_multiline = 0
        next
    }
    /^  description:/ {
        sub(/^  description: */, "")
        description = $0
        in_multiline = 0
        next
    }
    /^  command: *\|/ {
        in_multiline = 1
        command = ""
        next
    }
    /^  command:/ {
        sub(/^  command: */, "")
        command = $0
        in_multiline = 0
        next
    }
    /^  tags:/ {
        sub(/^  tags: *\[/, "")
        sub(/\].*/, "")
        gsub(/, */, ",")
        tags = $0
        in_multiline = 0
        next
    }
    in_multiline && /^    / {
        sub(/^    /, "")
        if (command != "") command = command "\\n"
        command = command $0
        next
    }
    END {
        if (entry_idx >= 0) {
            print entry_idx "|" category "|" description "|" tags "|" command
        }
    }
    ' "$file"
}

check_cheat_file() {
    if [ ! -f "$CHEAT_FILE" ]; then
        msg_error "Error: Cheat file not found: $CHEAT_FILE"
        exit 1
    fi
}

format_entry() {
    local entry="$1"
    local category=$(echo "$entry" | cut -d'|' -f2)
    local description=$(echo "$entry" | cut -d'|' -f3)
    local tags=$(echo "$entry" | cut -d'|' -f4 | tr ',' ', ')
    local command=$(echo "$entry" | cut -d'|' -f5 | sed 's/\\n/\n/g')
    
    echo -e "${BLUE}[$category]${NC} $description"
    echo -e "${YELLOW}Tags:${NC} $tags"
    echo -e "${GREEN}Command:${NC} $command"
}



search_entries() {
    check_cheat_file
    local query="$1"
    local entries=$(parse_yaml "$CHEAT_FILE")
    local found=0
    
    while IFS= read -r entry; do
        if echo "$entry" | grep -qi "$query"; then
            format_entry "$entry"
            echo ""
            found=$((found + 1))
        fi
    done <<< "$entries"
    
    if [ $found -eq 0 ]; then
        msg_warn "No entries found matching: $query"
    else
        msg_success "Found $found entry(ies)"
    fi
}

copy_command() {
    check_cheat_file
    local query="$1"
    local entries=$(parse_yaml "$CHEAT_FILE")
    local found=0
    local matches=()
    
    while IFS= read -r entry; do
        if echo "$entry" | grep -qi "$query"; then
            matches+=("$entry")
            found=$((found + 1))
        fi
    done <<< "$entries"
    
    if [ $found -eq 0 ]; then
        msg_error "No entry found matching: $query"
        exit 1
    elif [ $found -eq 1 ]; then
        local entry="${matches[0]}"
        local category=$(echo "$entry" | cut -d'|' -f2)
        local description=$(echo "$entry" | cut -d'|' -f3)
        local command=$(echo "$entry" | cut -d'|' -f5 | sed 's/\\n/\n/g')
        
        echo -e "${BLUE}[$category]${NC} $description"
        echo -e "${GREEN}Command:${NC}"
        echo -e "$command"
        echo ""
        copy_to_clipboard "$command"
    else
        msg_warn "Found $found matches. Please be more specific:"
        echo ""
        for entry in "${matches[@]}"; do
            format_entry "$entry"
            echo ""
        done
        exit 1
    fi
}

add_entry() {
    check_cheat_file
    
    msg_success "Add new cheat entry"
    echo ""
    
    read -p "Category: " category
    read -p "Description: " description
    read -p "Command: " command
    read -p "Tags (comma-separated): " tags_input
    
    IFS=',' read -ra tags_array <<< "$tags_input"
    local tags_yaml="["
    for i in "${!tags_array[@]}"; do
        local tag=$(echo "${tags_array[$i]}" | xargs) # trim whitespace
        if [ $i -gt 0 ]; then
            tags_yaml+=", "
        fi
        tags_yaml+="$tag"
    done
    tags_yaml+="]"
    
    cat >> "$CHEAT_FILE" <<EOF

- category: $category
  description: $description
  command: $command
  tags: $tags_yaml
EOF
    
    echo ""
    msg_success "✓ Entry added successfully"
}

list_entries() {
    check_cheat_file
    local entries=$(parse_yaml "$CHEAT_FILE")
    local count=0
    
    while IFS= read -r entry; do
        format_entry "$entry"
        echo ""
        count=$((count + 1))
    done <<< "$entries"
    
    msg_success "Total: $count entry(ies)"
}

edit_file() {
    check_cheat_file
    ${EDITOR:-vi} "$CHEAT_FILE"
}

usage() {
    cat << EOF
cheat - Personal cheat sheet manager

Usage:
  cheat search <query>     Search and list matching entries
  cheat copy <query>       Show and copy matching command to clipboard
  cheat add                Add new entry interactively
  cheat list               List all entries
  cheat edit               Edit cheat file in editor
  cheat help               Show this help

Environment:
  CHEAT_FILE              Path to cheat sheet YAML file
                          (default: $CHEAT_FILE)

Examples:
  cheat search maven       # Search for maven entries
  cheat copy postgres      # Copy postgres command (if unique match)
  cheat add                # Add new entry
  cheat list               # Show all entries
EOF
}

# Main
main() {
    case "${1:-}" in
        add)
            add_entry
            ;;
        search)
            if [ -z "${2:-}" ]; then
                msg_error "Error: search requires a query"
                exit 1
            fi
            search_entries "$2"
            ;;
        copy)
            if [ -z "${2:-}" ]; then
                msg_error "Error: copy requires a query"
                exit 1
            fi
            copy_command "$2"
            ;;
        list)
            list_entries
            ;;
        edit)
            edit_file
            ;;
        help|--help|-h)
            usage
            ;;
        "")
            usage
            ;;
        *)
            msg_error "Error: Unknown command: $1"
            echo "Run 'cheat help' for usage"
            exit 1
            ;;
    esac
}

main "$@"
