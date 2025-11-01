#!/bin/bash

# Terraform Docker Demo Setup Script
# This script sets up the environment for the FREE Docker-based Terraform demonstration

set -e  # Exit on any error

echo "🐳 Setting up Terraform Docker Demo (100% FREE!)"
echo "================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_highlight() {
    echo -e "${PURPLE}[HIGHLIGHT]${NC} $1"
}

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    print_error "This script is designed for macOS. Please adapt for your OS."
    exit 1
fi

print_highlight "🎯 This demo is 100% FREE - No AWS charges!"

# Check if Docker is installed and running
print_status "Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker Desktop:"
    echo "  https://www.docker.com/products/docker-desktop"
    exit 1
fi

if ! docker info &> /dev/null; then
    print_error "Docker is not running. Please start Docker Desktop."
    exit 1
fi

print_success "Docker is installed and running: $(docker --version)"

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    print_error "Homebrew is not installed. Please install it first:"
    echo "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
    exit 1
fi

print_success "Homebrew is installed"

# Install Terraform if not already installed
if ! command -v terraform &> /dev/null; then
    print_status "Installing Terraform..."
    brew install terraform
    print_success "Terraform installed successfully"
else
    print_success "Terraform is already installed: $(terraform version -json | jq -r '.terraform_version')"
fi

# Install jq if not already installed
if ! command -v jq &> /dev/null; then
    print_status "Installing jq..."
    brew install jq
    print_success "jq installed successfully"
else
    print_success "jq is already installed"
fi

# Create terraform.tfvars from example
if [ ! -f "terraform.tfvars" ]; then
    print_status "Creating terraform.tfvars from example..."
    cp terraform.tfvars.example terraform.tfvars
    print_success "Created terraform.tfvars"
    print_warning "You can edit terraform.tfvars to customize the demo"
else
    print_success "terraform.tfvars already exists"
fi

# Check if ports are available
print_status "Checking if required ports are available..."
ports=(8080 3306 9090)
for port in "${ports[@]}"; do
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        print_warning "Port $port is already in use. The demo might not work properly."
        print_warning "You can change ports in terraform.tfvars"
    else
        print_success "Port $port is available"
    fi
done

# Initialize Terraform
print_status "Initializing Terraform..."
terraform init
print_success "Terraform initialized"

# Validate Terraform configuration
print_status "Validating Terraform configuration..."
terraform validate
print_success "Terraform configuration is valid"

# Show what will be created
print_status "Showing what will be created..."
terraform plan

echo ""
print_highlight "🎉 Setup complete! This demo is 100% FREE!"
echo ""
print_highlight "💰 Cost: $0.00 (No AWS charges!)"
print_highlight "🐳 Uses: Docker containers on your local machine"
print_highlight "⚡ Speed: Fast local execution"
echo ""
echo "Next steps:"
echo "1. Run: ./demo.sh (for interactive demo)"
echo "2. Or run: terraform apply (to create infrastructure)"
echo "3. Run: terraform destroy (when done)"
echo ""
echo "Available commands:"
echo "  terraform plan     - Show what will be created"
echo "  terraform apply    - Create the Docker infrastructure"
echo "  terraform show     - Show current state"
echo "  terraform destroy  - Destroy the infrastructure"
echo "  terraform output   - Show output values"
echo ""
print_highlight "🌐 After applying, visit: http://localhost:8080"
print_highlight "📊 Monitoring: http://localhost:9090"

