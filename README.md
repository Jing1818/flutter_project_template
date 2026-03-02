# Flutter Template Project Documentation

## 🚀 Quick Start

### 1. Setup Global CLI
Run the setup script once to enable the global `create-flutter-app` command:

```bash
./setup_env.sh
source ~/.zshrc  # Or ~/.bashrc
```

### 2. Create a New Project
Now you can create a new Flutter project from anywhere:

```bash
create-flutter-app my_awesome_app
```

This will:
- Create a standard Flutter project.
- Integrate `shared` and `api_sdk` modules.
- Apply the application template structure.
- Install dependencies.

---

## 📦 Dependency Management (Versioning)

### Local Development (Default)
By default, the template configures `pubspec.yaml` to use local path dependencies for `shared` and `api_sdk`:

```yaml
dependencies:
  shared:
    path: ./shared
  api_sdk:
    path: ./api_sdk
```

This is ideal for standalone projects where you want to modify the core modules alongside your app.

### Git Versioning (Recommended for Teams)
If you push this template repo to a remote Git server, you can reference specific versions of `shared` and `api_sdk` in your other projects.

**1. Tagging Versions**
In this template repository:
```bash
git tag v1.0.0
git push origin v1.0.0
```

**2. Using in Other Projects**
Update your project's `pubspec.yaml` to point to the Git repository:

```yaml
dependencies:
  shared:
    git:
      url: https://github.com/your-username/flutter_project_template.git
      path: shared
      ref: v1.0.0
  
  api_sdk:
    git:
      url: https://github.com/your-username/flutter_project_template.git
      path: api_sdk
      ref: v1.0.0
```

This ensures your projects use a stable, locked version of the core libraries.
