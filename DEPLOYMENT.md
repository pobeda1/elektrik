# Deployment Guide for Elektrik Website

## Overview
This guide will help you deploy your Elektrik website to GitHub and Netlify using the automated deployment script.

## Prerequisites
Before deploying, you need to obtain authentication tokens for both GitHub and Netlify.

### 1. GitHub Personal Access Token
1. Go to [GitHub Settings > Developer settings > Personal access tokens](https://github.com/settings/tokens)
2. Click "Generate new token (classic)"
3. Select these scopes:
   - `repo` (Full control of private repositories)
   - `workflow` (Update GitHub Action workflows)
4. Click "Generate token" and copy the token

### 2. Netlify Personal Access Token
1. Go to [Netlify Account Settings > Applications](https://app.netlify.com/user/applications#personal-access-tokens)
2. Click "New application"
3. Select "Personal access token"
4. Give it a name like "Elektrik Website Deploy"
5. Copy the token

## Setup Environment Variables

### Option 1: Add to your shell profile (Recommended)
Add these lines to your `~/.zshrc` or `~/.bash_profile`:

```bash
export GITHUB_TOKEN="your_github_token_here"
export NETLIFY_AUTH_TOKEN="your_netlify_token_here"
```

Then reload your shell:
```bash
source ~/.zshrc  # or source ~/.bash_profile
```

### Option 2: Set temporarily
Run these commands in your terminal before deploying:
```bash
export GITHUB_TOKEN="your_github_token_here"
export NETLIFY_AUTH_TOKEN="your_netlify_token_here"
```

## Running the Deployment

1. **Navigate to your project directory:**
   ```bash
   cd smlb_websites/elektrik
   ```

2. **Run the deployment script:**
   ```bash
   ./deploy.sh
   ```

## What the Script Does

1. **Builds the project** - Runs `npm run build` to create production files
2. **Initializes Git** - Sets up git repository if not already present
3. **Creates GitHub repository** - Creates a new public repository with your project
4. **Pushes to GitHub** - Uploads all files to your GitHub repository
5. **Creates Netlify site** - Creates a new Netlify deployment
6. **Deploys to Netlify** - Uploads built files to Netlify

## Expected Output

After successful deployment, you'll see:
```
=== Deployment Complete ===
GitHub: https://github.com/yourusername/elektrik
Live site: https://your-site-name.netlify.app
```

## Post-Deployment Steps

1. **Test the live site** - Visit the Netlify URL and verify everything works
2. **Run Lighthouse audit** - Check performance and SEO scores
3. **Test mobile responsiveness** - Verify on different devices
4. **Check all links and forms** - Ensure everything functions properly
5. **Submit sitemap to Google** - Add to Google Search Console for better SEO

## Troubleshooting

### Common Issues

**"GITHUB_TOKEN not found"**
- Ensure you set the environment variable correctly
- Verify the token is valid and has proper scopes

**"Build failed"**
- Run `npm run build` locally to check for errors
- Fix any TypeScript/compilation errors

**"Failed to create repository"**
- Check if a repository with the same name already exists
- Verify your GitHub token has repository creation permissions

**"Failed to create Netlify site"**
- Ensure your Netlify token is valid
- Check if you have reached your site limit

## File Structure After Deployment

```
elektrik/
├── .git/                 # Git repository
├── .netlify/            # Netlify configuration
├── dist/                # Built files for deployment
├── src/                 # Source code
├── public/              # Static assets
├── deploy.sh            # Deployment script
└── package.json         # Dependencies
```

## GitHub Repository

Your code will be available at:
`https://github.com/yourusername/elektrik`

## Live Website

Your website will be live at:
`https://your-site-name.netlify.app`

## Custom Domain (Optional)

To use a custom domain:
1. Go to Netlify dashboard > Domain management
2. Add your custom domain
3. Follow Netlify's DNS setup instructions

## Updates

To deploy updates after making changes:
1. Make your changes to the code
2. Run `./deploy.sh` again
3. Changes will be automatically pushed to GitHub and Netlify