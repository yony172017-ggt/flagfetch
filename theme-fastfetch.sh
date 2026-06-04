#!/bin/bash

# Theme FastFetch Script for Arch Linux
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
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

# Default countries (Historical & Modern)
DEFAULT_COUNTRIES=("SU" "RS" "NG" "ET" "GE" "US" "FR" "EG" "BC" "BSA")

# Function to display usage information
usage() {
    echo -e "${MAGENTA}╔═════════════════════════════════════════╗${NC}"
    echo -e "${MAGENTA}║${NC}  ${CYAN}FastFetch Theme Script for Arch Linux${NC}  ${MAGENTA}║${NC}"
    echo -e "${MAGENTA}╚═════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${YELLOW}Usage:${NC} $0 [terminal] [flag]"
    echo ""
    echo -e "${YELLOW}Terminal Options:${NC}"
    echo "  1, kitty      - Use Kitty terminal graphics protocol"
    echo "  2, sixel      - Use Sixel graphics protocol"
    echo ""
    echo -e "${YELLOW}Flag Options:${NC}"
    echo "  all, 195      - Display all 195 country flags"
    echo "  default       - Display default flags: ${DEFAULT_COUNTRIES[@]}"
    echo "  none          - No flag display"
    echo "  custom        - Custom flag configuration"
    echo ""
    echo -e "${YELLOW}Examples:${NC}"
    echo "  $0 kitty all"
    echo "  $0 1 195"
    echo "  $0 sixel default"
    echo "  $0 2 none"
}

# Function to check if running on Arch Linux
check_arch_linux() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        if [[ "$ID" != "arch" ]]; then
            echo -e "${YELLOW}⚠ Warning: This script is optimized for Arch Linux${NC}"
            echo -e "${YELLOW}Current OS: $PRETTY_NAME${NC}"
        else
            echo -e "${GREEN}✓ Arch Linux detected${NC}"
        fi
    fi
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
        default)
            echo "default"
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

# Function to generate fastfetch configuration for Arch Linux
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
        default)
            # Build JSON array for default countries
            local countries_json='['
            for i in "${!DEFAULT_COUNTRIES[@]}"; do
                countries_json+="\"${DEFAULT_COUNTRIES[$i]}\""
                if [ $i -lt $((${#DEFAULT_COUNTRIES[@]} - 1)) ]; then
                    countries_json+=", "
                fi
            done
            countries_json+=']'
            flag_config='"type": "custom", "countries": '"$countries_json"
            ;;
        none)
            flag_config='"type": "none"'
            ;;
        custom)
            flag_config='"type": "custom", "countries": ["US", "CA", "UK", "DE", "FR", "JP", "CN"]'
            ;;
    esac

    # Generate the fastfetch configuration file for Arch Linux
    cat > "$config_file" << EOF
{
    // FastFetch Configuration for Arch Linux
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
            "keys": "blue",
            "values": "white"
        }
    },

    "modules": [
        "title",
        "separator",
        "os",
        "kernel",
        "uptime",
        "separator",
        "cpu",
        "gpu",
        "memory",
        "disk",
        "separator",
        "shell",
        "terminal",
        "terminalfont",
        "de",
        "wm"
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
    local aliases_file="$HOME/.bashrc"
    local alias_name="fastfetch-$terminal-$flags"

    # Check if alias already exists
    if grep -q "alias $alias_name=" "$aliases_file" 2>/dev/null; then
        echo -e "${YELLOW}⚠ Alias ${CYAN}$alias_name${YELLOW} already exists${NC}"
    else
        echo "" >> "$aliases_file"
        echo "# FastFetch Theme Alias (Generated: $(date))" >> "$aliases_file"
        echo "alias $alias_name='fastfetch --config \$HOME/.config/fastfetch/config.jsonc'" >> "$aliases_file"
        echo -e "${GREEN}✓ Alias added: ${CYAN}$alias_name${NC}"
        echo -e "${YELLOW}  Reload shell: ${CYAN}source ~/.bashrc${NC}"
    fi
}

# Function to install fastfetch if not present
install_fastfetch() {
    if ! command -v fastfetch &> /dev/null; then
        echo -e "${YELLOW}FastFetch not found. Installing...${NC}"
        if command -v pacman &> /dev/null; then
            echo -e "${CYAN}Running: sudo pacman -S fastfetch${NC}"
            sudo pacman -S --noconfirm fastfetch
            echo -e "${GREEN}✓ FastFetch installed${NC}"
        else
            echo -e "${RED}Error: pacman not found. Please install fastfetch manually.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✓ FastFetch is installed${NC}"
    fi
}

# Function to apply the theme
apply_theme() {
    local terminal=$1
    local flags=$2

    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}Applying FastFetch Theme for Arch Linux...${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  Terminal: ${CYAN}$terminal${NC}"
    echo -e "  Flags: ${CYAN}$flags${NC}"
    if [ "$flags" = "default" ]; then
        echo -e "  Countries: ${CYAN}${DEFAULT_COUNTRIES[@]}${NC}"
    fi
    echo ""

    install_fastfetch

    if generate_config "$terminal" "$flags"; then
        echo -e "${GREEN}✓ Configuration generated successfully${NC}"
        echo -e "  Config location: ${CYAN}$HOME/.config/fastfetch/config.jsonc${NC}"
    else
        echo -e "${RED}✗ Failed to generate configuration${NC}"
        exit 1
    fi

    create_aliases "$terminal" "$flags"

    echo ""
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}Theme applied successfully!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo -e "${YELLOW}Test your configuration:${NC}"
    echo -e "  ${CYAN}fastfetch${NC}"
    echo ""
    echo -e "${YELLOW}Or use the alias:${NC}"
    echo -e "  ${CYAN}fastfetch-$terminal-$flags${NC}"
}

# Main script logic
main() {
    # Check if running on Arch Linux
    check_arch_linux
    echo ""

    # Check if at least one argument is provided
    if [[ $# -lt 1 ]]; then
        usage
        exit 0
    fi

    # Default values
    local terminal="kitty"
    local flags="default"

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
