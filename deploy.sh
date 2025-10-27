#!/bin/bash

# SMLB Website Deployment Script - FULLY AUTOMATED
# Deploys Astro project to GitHub and Netlify with ZERO manual input
# Requires: $GITHUB_TOKEN and $NETLIFY_AUTH_TOKEN in environment

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if we're in a project directory
if [ ! -f "package.json" ]; then
    echo -e "${RED}Error: package.json not found. Run this script from your project directory.${NC}"
    exit 1
fi

# Check for required environment variables
if [ -z "$GITHUB_TOKEN" ]; then
    echo -e "${RED}Error: GITHUB_TOKEN not found in environment.${NC}"
    echo "Add to ~/.zshrc: export GITHUB_TOKEN=your_token_here"
    exit 1
fi

if [ -z "$NETLIFY_AUTH_TOKEN" ]; then
    echo -e "${RED}Error: NETLIFY_AUTH_TOKEN not found in environment.${NC}"
    echo "Check ~/.zshrc for the token"
    exit 1
fi

# Get project name from directory - NO PROMPTS
PROJECT_NAME=$(basename "$PWD")
REPO_NAME="$PROJECT_NAME"
echo -e "${GREEN}Deploying project: $PROJECT_NAME${NC}"

# Get GitHub username from token automatically
echo -e "${GREEN}Getting GitHub username from token...${NC}"
GITHUB_USER=$(curl -s -H "Authorization: token $GITHUB_TOKEN" https://api.github.com/user | grep -o '"login": "[^"]*' | cut -d'"' -f4)

if [ -z "$GITHUB_USER" ]; then
    echo -e "${RED}Error: Could not get GitHub username from token.${NC}"
    exit 1
fi

echo -e "${GREEN}Using GitHub account: $GITHUB_USER${NC}"

# Build the project
echo -e "${GREEN}Building project...${NC}"
npm run build

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed. Fix errors before deploying.${NC}"
    exit 1
fi

# Check if git repo exists
if [ ! -d ".git" ]; then
    echo -e "${YELLOW}Initializing git repository...${NC}"
    git init
    git branch -M main
    git config user.email "deploy@smlb-websites.local"
    git config user.name "SMLB Deploy Bot"
fi

# Create GitHub repository
echo -e "${GREEN}Creating GitHub repository...${NC}"

REPO_CHECK=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Authorization: token $GITHUB_TOKEN" \
    "https://api.github.com/repos/$GITHUB_USER/$REPO_NAME")

if [ "$REPO_CHECK" = "200" ]; then
    echo -e "${YELLOW}Repository already exists on GitHub${NC}"
else
    CREATE_RESPONSE=$(curl -s -X POST \
        -H "Authorization: token $GITHUB_TOKEN" \
        -H "Accept: application/vnd.github.v3+json" \
        https://api.github.com/user/repos \
        -d "{\"name\":\"$REPO_NAME\",\"private\":false,\"description\":\"SMLB website - $PROJECT_NAME\"}")

    if echo "$CREATE_RESPONSE" | grep -q "\"id\""; then
        echo -e "${GREEN}Repository created successfully${NC}"
    else
        echo -e "${RED}Failed to create repository${NC}"
        echo "$CREATE_RESPONSE"
        exit 1
    fi
fi

# Add remote with token authentication
if ! git remote | grep -q "origin"; then
    git remote add origin "https://${GITHUB_TOKEN}@github.com/$GITHUB_USER/$REPO_NAME.git"
else
    git remote set-url origin "https://${GITHUB_TOKEN}@github.com/$GITHUB_USER/$REPO_NAME.git"
fi

# Stage and commit all files
echo -e "${GREEN}Committing files...${NC}"
git add .

if git diff --staged --quiet; then
    echo -e "${YELLOW}No changes to commit${NC}"
else
    git commit -m "Deploy: $(date +'%Y-%m-%d %H:%M:%S')"
fi

# Push to GitHub
echo -e "${GREEN}Pushing to GitHub...${NC}"
git push -u origin main --force

echo -e "${GREEN}✓ Pushed to GitHub: https://github.com/$GITHUB_USER/$REPO_NAME${NC}"

# Deploy to Netlify using API (NO INTERACTIVE PROMPTS)
echo -e "${GREEN}Deploying to Netlify...${NC}"

# Check if already linked to a site
if [ -f ".netlify/state.json" ]; then
    SITE_ID=$(cat .netlify/state.json | grep -o '"siteId":"[^"]*' | cut -d'"' -f4)
    echo -e "${YELLOW}Using existing Netlify site: $SITE_ID${NC}"
else
    # Create new site via API
    echo -e "${GREEN}Creating new Netlify site...${NC}"
    SITE_NAME="$PROJECT_NAME-$(date +%s)"

    SITE_RESPONSE=$(curl -s -X POST 'https://api.netlify.com/api/v1/sites' \
        -H "Authorization: Bearer $NETLIFY_AUTH_TOKEN" \
        -H 'Content-Type: application/json' \
        -d "{\"name\": \"$SITE_NAME\"}")

    SITE_ID=$(echo "$SITE_RESPONSE" | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)

    if [ -z "$SITE_ID" ]; then
        echo -e "${RED}Failed to create Netlify site${NC}"
        echo "$SITE_RESPONSE"
        exit 1
    fi

    # Save site ID
    mkdir -p .netlify
    echo "{\"siteId\":\"$SITE_ID\"}" > .netlify/state.json
    echo -e "${GREEN}Created Netlify site: $SITE_ID${NC}"
fi

# Check if netlify-cli is installed
if ! command -v netlify &> /dev/null; then
    echo -e "${YELLOW}Installing Netlify CLI...${NC}"
    npm install -g netlify-cli
fi

# Deploy to Netlify (now it won't ask questions because site is linked)
echo -e "${GREEN}Uploading files to Netlify...${NC}"
DEPLOY_OUTPUT=$(netlify deploy --prod --dir=dist --auth=$NETLIFY_AUTH_TOKEN 2>&1)

# Extract the live URL from output
NETLIFY_URL=$(echo "$DEPLOY_OUTPUT" | grep -o 'https://[^/]*\.netlify\.app' | head -1)

if [ -z "$NETLIFY_URL" ]; then
    echo -e "${YELLOW}Deployment output:${NC}"
    echo "$DEPLOY_OUTPUT"
else
    echo -e "${GREEN}✓ Deployed to Netlify: $NETLIFY_URL${NC}"
fi

echo ""
echo -e "${GREEN}=== Deployment Complete ===${NC}"
echo -e "GitHub: https://github.com/$GITHUB_USER/$REPO_NAME"
echo -e "Live site: $NETLIFY_URL"
echo ""
echo "Next steps:"
echo "1. Run Lighthouse audit on live site"
echo "2. Verify all links and forms work"
echo "3. Check mobile responsiveness"
echo "4. Submit sitemap to Google Search Console"