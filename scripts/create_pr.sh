#!/bin/bash

# Helper script for creating Pull Requests in Gitea
# Usage: ./scripts/create_pr.sh "feature-branch-name" "PR Title" "Description"

set -e

BRANCH_NAME=$1
PR_TITLE=$2
PR_DESCRIPTION=$3

if [ -z "$BRANCH_NAME" ] || [ -z "$PR_TITLE" ]; then
    echo "Usage: $0 <branch-name> <pr-title> <description>"
    exit 1
fi

echo "🚀 Creating Pull Request Workflow"
echo "📝 Branch: $BRANCH_NAME"
echo "📋 Title: $PR_TITLE"
echo ""

# Create branch
echo "Creating branch..."
git checkout -b "$BRANCH_NAME"

echo "✅ Branch created!"
echo ""
echo "Now make your code changes..."
echo ""
echo "After changes, run:"
echo "  git add ."
echo "  git commit -m '$PR_TITLE'"
echo "  git push origin $BRANCH_NAME"
echo ""
echo "Then create PR in Gitea web interface"
