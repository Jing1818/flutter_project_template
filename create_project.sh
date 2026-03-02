#!/bin/bash

if [ -z "$1" ]; then
  echo "Usage: ./create_project.sh <project_name>"
  exit 1
fi

PROJECT_NAME=$1
# Ensure TEMPLATE_DIR is absolute and robust
TEMPLATE_DIR=$(cd "$(dirname "$0")" && pwd)

# Check if we are inside the new project directory (prevent recursive copy if user runs from parent)
CURRENT_DIR=$(pwd)
if [[ "$CURRENT_DIR" == "$TEMPLATE_DIR" ]]; then
  echo "⚠️  Please run this script from the directory where you want to create the project."
  echo "Example: cd ~/Projects && $TEMPLATE_DIR/create_project.sh my_new_app"
  exit 1
fi

echo "🚀 Creating new Flutter project: $PROJECT_NAME..."

# 1. Create standard Flutter project
flutter create "$PROJECT_NAME"

if [ ! -d "$PROJECT_NAME" ]; then
  echo "❌ Failed to create project."
  exit 1
fi

echo "📦 Copying modules and assets..."

# 2. Copy shared modules
cp -r "$TEMPLATE_DIR/api_sdk" "$PROJECT_NAME/"
cp -r "$TEMPLATE_DIR/shared" "$PROJECT_NAME/"

# 3. Copy Template Code
# Remove default lib
rm -rf "$PROJECT_NAME/lib"
# Copy template lib
cp -r "$TEMPLATE_DIR/app_template/lib" "$PROJECT_NAME/"
# Copy assets
cp -r "$TEMPLATE_DIR/app_template/assets" "$PROJECT_NAME/"
# Copy analysis options
cp "$TEMPLATE_DIR/app_template/analysis_options.yaml" "$PROJECT_NAME/" 2>/dev/null || true

# 4. Configure Pubspec
echo "⚙️ Configuring dependencies..."
cp "$TEMPLATE_DIR/app_template/pubspec.yaml" "$PROJECT_NAME/"

# Update package name
# Use sed compatible with macOS and Linux
if [[ "$OSTYPE" == "darwin"* ]]; then
  sed -i '' "s/name: app_template/name: $PROJECT_NAME/" "$PROJECT_NAME/pubspec.yaml"
  # Update paths to be local
  sed -i '' "s|path: ../api_sdk|path: ./api_sdk|" "$PROJECT_NAME/pubspec.yaml"
  sed -i '' "s|path: ../shared|path: ./shared|" "$PROJECT_NAME/pubspec.yaml"
else
  sed -i "s/name: app_template/name: $PROJECT_NAME/" "$PROJECT_NAME/pubspec.yaml"
  sed -i "s|path: ../api_sdk|path: ./api_sdk|" "$PROJECT_NAME/pubspec.yaml"
  sed -i "s|path: ../shared|path: ./shared|" "$PROJECT_NAME/pubspec.yaml"
fi

# 5. Fix imports in lib/
# We need to replace 'package:tree_hole_app/' with 'package:$PROJECT_NAME/' in all dart files
echo "🔧 Updating import paths..."
if [[ "$OSTYPE" == "darwin"* ]]; then
  find "$PROJECT_NAME/lib" -name "*.dart" -print0 | xargs -0 sed -i '' "s/package:tree_hole_app/package:$PROJECT_NAME/g"
else
  find "$PROJECT_NAME/lib" -name "*.dart" -print0 | xargs -0 sed -i "s/package:tree_hole_app/package:$PROJECT_NAME/g"
fi

# 6. Install dependencies
echo "📥 Installing dependencies..."
cd "$PROJECT_NAME"
flutter pub get

echo "✅ Project $PROJECT_NAME created successfully!"
echo "👉 cd $PROJECT_NAME"
echo "👉 flutter run"
