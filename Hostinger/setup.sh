#!/bin/bash

# ═══════════════════════════════════════════════════════════════════════════
#                    OPENCLAW VPS AUTO-SETUP SCRIPT
# ═══════════════════════════════════════════════════════════════════════════
# This script automates the complete OpenClaw setup on a fresh Ubuntu VPS
# Run as root: sudo bash setup.sh
# ═══════════════════════════════════════════════════════════════════════════

set -e  # Exit on any error

# ─────────────────────────────────────────────────────────────────────────────
# CONFIGURATION (Edit these before running!)
# ─────────────────────────────────────────────────────────────────────────────
DOMAIN=""                    # e.g., "openclaw.yourdomain.com"
EMAIL=""                     # Your email for SSL certificate
OPENAI_API_KEY=""            # Your OpenAI API key
CREATE_USER="openclaw"       # Username to create

# ─────────────────────────────────────────────────────────────────────────────
# COLORS FOR OUTPUT
# ─────────────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ─────────────────────────────────────────────────────────────────────────────
# HELPER FUNCTIONS
# ─────────────────────────────────────────────────────────────────────────────
print_header() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}→ $1${NC}"
}

# ─────────────────────────────────────────────────────────────────────────────
# CHECK REQUIREMENTS
# ─────────────────────────────────────────────────────────────────────────────
check_requirements() {
    print_header "Checking Requirements"

    # Check if root
    if [ "$EUID" -ne 0 ]; then
        print_error "This script must be run as root (use sudo)"
        exit 1
    fi
    print_success "Running as root"

    # Check Ubuntu version
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        if [[ "$ID" != "ubuntu" ]]; then
            print_warning "This script is designed for Ubuntu. Detected: $ID"
        else
            print_success "Operating system: Ubuntu $VERSION_ID"
        fi
    fi

    # Check configuration
    if [ -z "$DOMAIN" ]; then
        print_warning "DOMAIN not set - SSL setup will be skipped"
    fi

    if [ -z "$OPENAI_API_KEY" ]; then
        print_warning "OPENAI_API_KEY not set - you'll need to configure it manually"
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# SYSTEM UPDATE
# ─────────────────────────────────────────────────────────────────────────────
update_system() {
    print_header "Updating System"

    print_info "Updating package lists..."
    apt update -qq

    print_info "Upgrading packages..."
    apt upgrade -y -qq

    print_success "System updated"
}

# ─────────────────────────────────────────────────────────────────────────────
# INSTALL DEPENDENCIES
# ─────────────────────────────────────────────────────────────────────────────
install_dependencies() {
    print_header "Installing Dependencies"

    print_info "Installing essential packages..."
    apt install -y -qq \
        curl \
        wget \
        git \
        nano \
        unzip \
        software-properties-common \
        ca-certificates \
        gnupg \
        lsb-release \
        ufw \
        fail2ban

    print_success "Dependencies installed"
}

# ─────────────────────────────────────────────────────────────────────────────
# CREATE USER
# ─────────────────────────────────────────────────────────────────────────────
create_user() {
    print_header "Creating User: $CREATE_USER"

    if id "$CREATE_USER" &>/dev/null; then
        print_warning "User $CREATE_USER already exists"
    else
        adduser --disabled-password --gecos "" $CREATE_USER
        print_success "User $CREATE_USER created"
    fi

    # Add to sudo group
    usermod -aG sudo $CREATE_USER
    print_success "User added to sudo group"

    # Set up passwordless sudo for this script
    echo "$CREATE_USER ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/$CREATE_USER
}

# ─────────────────────────────────────────────────────────────────────────────
# CONFIGURE FIREWALL
# ─────────────────────────────────────────────────────────────────────────────
configure_firewall() {
    print_header "Configuring Firewall"

    print_info "Setting up UFW rules..."
    ufw --force reset

    ufw default deny incoming
    ufw default allow outgoing

    ufw allow OpenSSH
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw allow 18789/tcp

    ufw --force enable

    print_success "Firewall configured"
    ufw status
}

# ─────────────────────────────────────────────────────────────────────────────
# INSTALL DOCKER
# ─────────────────────────────────────────────────────────────────────────────
install_docker() {
    print_header "Installing Docker"

    if command -v docker &> /dev/null; then
        print_warning "Docker already installed"
        docker --version
    else
        print_info "Downloading Docker installation script..."
        curl -fsSL https://get.docker.com -o get-docker.sh
        sh get-docker.sh
        rm get-docker.sh
        print_success "Docker installed"
    fi

    # Install Docker Compose plugin
    print_info "Installing Docker Compose plugin..."
    apt install -y -qq docker-compose-plugin

    # Add user to docker group
    usermod -aG docker $CREATE_USER

    # Enable Docker on boot
    systemctl enable docker
    systemctl enable containerd

    # Configure Docker logging
    mkdir -p /etc/docker
    cat > /etc/docker/daemon.json <<EOF
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF

    systemctl restart docker

    print_success "Docker configured"
    docker --version
    docker compose version
}

# ─────────────────────────────────────────────────────────────────────────────
# INSTALL NGINX
# ─────────────────────────────────────────────────────────────────────────────
install_nginx() {
    print_header "Installing Nginx"

    apt install -y -qq nginx

    systemctl start nginx
    systemctl enable nginx

    print_success "Nginx installed"
}

# ─────────────────────────────────────────────────────────────────────────────
# INSTALL OPENCLAW
# ─────────────────────────────────────────────────────────────────────────────
install_openclaw() {
    print_header "Installing OpenClaw"

    # Switch to user home
    USER_HOME="/home/$CREATE_USER"

    print_info "Cloning OpenClaw repository..."
    sudo -u $CREATE_USER git clone https://github.com/openclaw/openclaw.git $USER_HOME/openclaw

    # Create configuration directory
    sudo -u $CREATE_USER mkdir -p $USER_HOME/.openclaw

    # Create environment file
    print_info "Creating environment configuration..."
    cat > $USER_HOME/.openclaw/.env <<EOF
# OpenClaw Environment Configuration
OPENAI_API_KEY=$OPENAI_API_KEY
OPENAI_MODEL=gpt-4o
OPENCLAW_GATEWAY_BIND=0.0.0.0
OPENCLAW_GATEWAY_PORT=18789
OPENCLAW_GATEWAY_TOKEN=$(openssl rand -hex 32)
EOF

    chown -R $CREATE_USER:$CREATE_USER $USER_HOME/.openclaw

    print_success "OpenClaw installed"
    print_info "Configuration at: $USER_HOME/.openclaw/.env"
}

# ─────────────────────────────────────────────────────────────────────────────
# CONFIGURE NGINX
# ─────────────────────────────────────────────────────────────────────────────
configure_nginx() {
    print_header "Configuring Nginx"

    if [ -z "$DOMAIN" ]; then
        print_warning "No domain configured, using IP-only configuration"

        cat > /etc/nginx/sites-available/openclaw <<EOF
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:18789;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 86400;
        proxy_send_timeout 86400;
    }
}
EOF
    else
        cat > /etc/nginx/sites-available/openclaw <<EOF
server {
    listen 80;
    server_name $DOMAIN;

    location / {
        proxy_pass http://127.0.0.1:18789;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 86400;
        proxy_send_timeout 86400;
    }
}
EOF
    fi

    # Enable site
    ln -sf /etc/nginx/sites-available/openclaw /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default

    # Test and restart
    nginx -t
    systemctl restart nginx

    print_success "Nginx configured"
}

# ─────────────────────────────────────────────────────────────────────────────
# INSTALL SSL CERTIFICATE
# ─────────────────────────────────────────────────────────────────────────────
install_ssl() {
    print_header "Installing SSL Certificate"

    if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
        print_warning "Skipping SSL - DOMAIN or EMAIL not configured"
        return
    fi

    print_info "Installing Certbot..."
    apt install -y -qq certbot python3-certbot-nginx

    print_info "Obtaining SSL certificate..."
    certbot --nginx -d $DOMAIN --non-interactive --agree-tos --email $EMAIL --redirect

    print_success "SSL certificate installed"
}

# ─────────────────────────────────────────────────────────────────────────────
# START OPENCLAW
# ─────────────────────────────────────────────────────────────────────────────
start_openclaw() {
    print_header "Starting OpenClaw"

    USER_HOME="/home/$CREATE_USER"

    print_info "Building and starting OpenClaw..."
    cd $USER_HOME/openclaw

    # Run as the openclaw user
    sudo -u $CREATE_USER docker compose build
    sudo -u $CREATE_USER docker compose up -d openclaw-gateway

    print_success "OpenClaw started"

    # Wait for startup
    sleep 5

    # Check status
    sudo -u $CREATE_USER docker compose ps
}

# ─────────────────────────────────────────────────────────────────────────────
# PRINT SUMMARY
# ─────────────────────────────────────────────────────────────────────────────
print_summary() {
    print_header "Setup Complete!"

    USER_HOME="/home/$CREATE_USER"
    GATEWAY_TOKEN=$(grep OPENCLAW_GATEWAY_TOKEN $USER_HOME/.openclaw/.env | cut -d'=' -f2)

    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}                    SETUP COMPLETE!                            ${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${BLUE}Access URLs:${NC}"
    if [ -n "$DOMAIN" ]; then
        echo -e "    Dashboard: ${GREEN}https://$DOMAIN${NC}"
        echo -e "    WebSocket: ${GREEN}wss://$DOMAIN/ws${NC}"
        echo -e "    API:       ${GREEN}https://$DOMAIN/api/${NC}"
    else
        echo -e "    Dashboard: ${GREEN}http://YOUR_VPS_IP:18789${NC}"
        echo -e "    WebSocket: ${GREEN}ws://YOUR_VPS_IP:18789/ws${NC}"
        echo -e "    API:       ${GREEN}http://YOUR_VPS_IP:18789/api/${NC}"
    fi
    echo ""
    echo -e "  ${BLUE}Gateway Token (SAVE THIS!):${NC}"
    echo -e "    ${YELLOW}$GATEWAY_TOKEN${NC}"
    echo ""
    echo -e "  ${BLUE}Useful Commands:${NC}"
    echo -e "    View logs:    ${GREEN}docker compose logs -f openclaw-gateway${NC}"
    echo -e "    Restart:      ${GREEN}docker compose restart openclaw-gateway${NC}"
    echo -e "    Stop:         ${GREEN}docker compose down${NC}"
    echo -e "    Start:        ${GREEN}docker compose up -d${NC}"
    echo ""
    echo -e "  ${BLUE}Configuration Files:${NC}"
    echo -e "    Environment:  ${GREEN}$USER_HOME/.openclaw/.env${NC}"
    echo -e "    OpenClaw:     ${GREEN}$USER_HOME/openclaw/${NC}"
    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# MAIN EXECUTION
# ─────────────────────────────────────────────────────────────────────────────
main() {
    clear
    echo ""
    echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                                                               ║${NC}"
    echo -e "${BLUE}║     🦞 OPENCLAW VPS AUTO-SETUP SCRIPT                        ║${NC}"
    echo -e "${BLUE}║                                                               ║${NC}"
    echo -e "${BLUE}║     This script will install and configure:                  ║${NC}"
    echo -e "${BLUE}║     - Docker & Docker Compose                                ║${NC}"
    echo -e "${BLUE}║     - Nginx (Reverse Proxy)                                  ║${NC}"
    echo -e "${BLUE}║     - OpenClaw AI Gateway                                    ║${NC}"
    echo -e "${BLUE}║     - SSL Certificate (Let's Encrypt)                        ║${NC}"
    echo -e "${BLUE}║                                                               ║${NC}"
    echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Run all setup steps
    check_requirements
    update_system
    install_dependencies
    create_user
    configure_firewall
    install_docker
    install_nginx
    install_openclaw
    configure_nginx
    install_ssl
    start_openclaw
    print_summary
}

# Run main function
main "$@"
