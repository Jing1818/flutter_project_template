#!/bin/bash

# Get the absolute path of the template directory
TEMPLATE_DIR=$(cd "$(dirname "$0")" && pwd)
SCRIPT_PATH="$TEMPLATE_DIR/create_project.sh"

echo "🛠️  Setting up global CLI for Flutter Template..."

# Determine Shell Config File
SHELL_CONFIG=""
if [[ "$SHELL" == */zsh ]]; then
  SHELL_CONFIG="$HOME/.zshrc"
elif [[ "$SHELL" == */bash ]]; then
  SHELL_CONFIG="$HOME/.bashrc"
else
  echo "⚠️  Unsupported shell: $SHELL. Please manually add the alias."
  echo "Alias command: alias create-flutter-app='$SCRIPT_PATH'"
  exit 1
fi

# Check if alias already exists
if grep -q "alias create-flutter-app=" "$SHELL_CONFIG"; then
  echo "ℹ️  Alias 'create-flutter-app' already exists in $SHELL_CONFIG"
  # Update it just in case path changed
  # Using sed to replace the line
  if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' "s|alias create-flutter-app=.*|alias create-flutter-app='$SCRIPT_PATH'|" "$SHELL_CONFIG"
  else
    sed -i "s|alias create-flutter-app=.*|alias create-flutter-app='$SCRIPT_PATH'|" "$SHELL_CONFIG"
  fi
  echo "✅ Updated alias to point to: $SCRIPT_PATH"
else
  echo "" >> "$SHELL_CONFIG"
  echo "# Flutter Template CLI" >> "$SHELL_CONFIG"
  echo "alias create-flutter-app='$SCRIPT_PATH'" >> "$SHELL_CONFIG"
  echo "✅ Added alias 'create-flutter-app' to $SHELL_CONFIG"
fi

echo ""
echo "🎉 Setup Complete!"
echo "👉 Please run 'source $SHELL_CONFIG' or restart your terminal."
echo "👉 Then you can run: create-flutter-app <project_name>"
