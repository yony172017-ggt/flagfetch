#!/bin/bash

# Theme FastFetch Script
# Allows you to customize fastfetch with different terminal output modes and flag displays
# Usage: ./theme-fastfetch.sh [terminal] [flag]
# Example: ./theme-fastfetch.sh kitty all

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to display usage information
usage() {
    echo -e "${CYAN}FastFetch Theme Script${NC}"
    echo -e "${YELLOW}Usage:${NC} $0 [terminal] [flag]"
    echo ""
    echo -e "${YELLOW}Terminal Options:${NC}"
    echo "  1, kitty      - Use Kitty terminal graphics protocol"
    echo "  2, sixel      - Use Sixel graphics protocol"
    echo ""
    echo -e "${YELLOW}Flag Options:${NC}"
    echo "  all, 195      - Display all 195 country flags"
    echo "  none          - No flag display"
    echo "  custom        - Custom flag configuration"
    echo ""
    echo -e "${YELLOW}Examples:${NC}"
    echo "  $0 kitty all"
    echo "  $0 1 195"
    echo "  $0 sixel all"
    echo "  $0 2 none"
}

# Function to validate terminal option
validate_terminal() {
    case "$1" in
        1|kitty)
            echo "kitty"
            ;;
        2|sixel)
            echo "sixel"
            ;;
        *)
            echo -e "${RED}Error: Invalid terminal option '$1'${NC}"
            usage
            exit 1
            ;;
    esac
}

# Function to validate flag option
validate_flags() {
    case "$1" in
        all|195)
            echo "all"
            ;;
        none)
            echo "none"
            ;;
        custom)
            echo "custom"
            ;;
        *)
            echo -e "${RED}Error: Invalid flag option '$1'${NC}"
            usage
            exit 1
            ;;
    esac
}

# Function to generate fastfetch configuration
generate_config() {
    local terminal=$1
    local flags=$2
    local config_dir="$HOME/.config/fastfetch"
    local config_file="$config_dir/config.jsonc"

    # Create config directory if it doesn't exist
    mkdir -p "$config_dir"

    # Determine logo mode based on terminal
    local logo_mode
    case "$terminal" in
        kitty)
            logo_mode="kitty"
            ;;
        sixel)
            logo_mode="sixel"
            ;;
    esac

    # Create configuration based on flags option
    local flag_config=""
    case "$flags" in
        all)
            flag_config='"type": "all"'
            ;;
        none)
            flag_config='"type": "none"'
            ;;
        custom)
            flag_config='"type": "custom", "countries": ["US", "CA", "UK", "DE", "FR", "JP", "CN"]'
            ;;
    esac

    # Generate the fastfetch configuration file
    cat > "$config_file" << EOF
{
    // FastFetch Configuration
    // Terminal: $terminal
    // Flag Display: $flags
    // Generated: $(date)

    "logo": {
        "type": "$logo_mode",
        "padding": {
            "top": 1,
            "bottom": 1
        }
    },

    "display": {
        "separator": "  ",
        "color": {
            "keys": "cyan",
            "values": "white"
        }
    },

    "modules": [
        "title",
        "separator",
        "os",
        "host",
        "uptime",
        "separator",
        "cpu",
        "gpu",
        "memory",
        "disk",
        "separator",
        "shell",
        "terminal",
        "terminalfont"
    ],

    "flags": {
        $flag_config
    }
}
EOF

    return 0
}

# Function to create fastfetch aliases
create_aliases() {
    local terminal=$1
    local flags=$2
    local aliases_file="$HOME/.fastfetch-aliases"

    cat >> "$aliases_file" << EOF

# FastFetch Theme Aliases
# Generated: $(date)

alias fastfetch-$terminal-$flags="fastfetch --config \$HOME/.config/fastfetch/config.jsonc"

EOF

    echo -e "${GREEN}Alias added: ${CYAN}fastfetch-$terminal-$flags${NC}"
}

# Function to apply the theme
apply_theme() {
    local terminal=$1
    local flags=$2

    echo -e "${BLUE}Applying FastFetch Theme...${NC}"
    echo -e "  Terminal: ${CYAN}$terminal${NC}"
    echo -e "  Flags: ${CYAN}$flags${NC}"

    if generate_config "$terminal" "$flags"; then
        echo -e "${GREEN}✓ Configuration generated successfully${NC}"
        echo -e "  Config location: ${CYAN}$HOME/.config/fastfetch/config.jsonc${NC}"
    else
        echo -e "${RED}✗ Failed to generate configuration${NC}"
        exit 1
    fi

    create_aliases "$terminal" "$flags"

    echo ""
    echo -e "${GREEN}Theme applied successfully!${NC}"
    echo -e "${YELLOW}Test your configuration:${NC}"
    echo -e "  ${CYAN}fastfetch${NC}"
}

# Main script logic
main() {
    # Check if at least one argument is provided
    if [[ $# -lt 1 ]]; then
        usage
        exit 0
    fi

    # Default values
    local terminal="kitty"
    local flags="all"

    # Parse arguments
    if [[ $# -ge 1 ]]; then
        terminal=$(validate_terminal "$1")
    fi

    if [[ $# -ge 2 ]]; then
        flags=$(validate_flags "$2")
    fi

    # Apply the theme
    apply_theme "$terminal" "$flags"
}

# Run main function with all arguments
main "$@"
