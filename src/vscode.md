# VSCode Extensions

> _Current setup: Windows 11, Git, Node.js, Python, Go, VS Code on two machines and VSCodium on one, telemetry off_

---

## Quick Reference

### Performance Impact Guide

- 🟢 Low: <50MB memory, minimal CPU usage
- 🟡 Medium: 50-100MB memory, moderate CPU usage
- 🔴 High: >100MB memory, significant CPU usage

### Status Definitions

- **Active**: Currently recommended and maintained
- **Standby**: Recommended but not currently installed
- **Replaced**: Superseded by native features
- **Deprecated**: No longer available/supported

---

## Summary Table

| Extension Name                   | Status     | Performance | Notes/Replacement                                       |
| -------------------------------- | ---------- | ----------- | ------------------------------------------------------- |
| autoDocstring                    | Active     | 🟢 Low      | Generating docstrings for Python                        |
| Claude Code                      | Active     | 🟡 Medium   | AI code assistant                                       |
| Editor Config                    | Active     | 🟢 Low      | Maintain consistent coding styles                       |
| Error Lens                       | Active     | 🟢 Low      | Shows ESLint, TypeScript and Python errors on the line  |
| ESLint                           | Active     | 🟢 Low      | JavaScript and TypeScript linting and code quality tool |
| GitLess                          | Active     | 🟢 Low      | VS Code `maattdd.gitless`, VSCodium `maaeettdd.gitless` |
| markdownlint                     | Active     | 🟢 Low      | Linting for Markdown files to ensure style consistency  |
| Prettier                         | Active     | 🟢 Low      | Code formatter                                          |
| Pretty TypeScript Errors         | Active     | 🟢 Low      | Readable TypeScript error messages                      |
| Python                           | Active     | 🟡 Medium   | Python development environment                          |
| Python Debugger                  | Active     | 🟡 Medium   | Python debugging support                                |
| Python Indent                    | Active     | 🟢 Low      | Python indentation                                      |
| Ruff                             | Active     | 🟢 Low      | Python linting, formatting and import sorting           |
| SonarQube for IDE                | Active     | 🔴 High     | Static analysis for JS, TS, Java, Python and secrets    |
| SVG                              | Active     | 🟢 Low      | SVG editing and visualization                           |
| Vitest                           | Active     | 🟡 Medium   | Run and debug Vitest tests                              |
| YAML                             | Active     | 🟡 Medium   | YAML validation, such as Kubernetes and GitHub Actions  |
| AREPL                            | Standby    | 🟡 Medium   | Real-time Python code evaluation                        |
| Django                           | Standby    | 🟡 Medium   | Django framework development                            |
| Playwright Test for VSCode       | Standby    | 🟡 Medium   | Run and debug tests. For projects with Playwright tests |
| Postman                          | Standby    | 🟡 Medium   | API development and testing                             |
| Pylance                          | Standby    | 🔴 High     | VS Code only. For projects that need type checking      |
| Tailwind CSS IntelliSense        | Standby    | 🟡 Medium   | Tailwind projects. Set `tailwindCSS.emmetCompletions`   |
| Auto Close Tag                   | Replaced   | 🟢 Low      | Native settings                                         |
| Auto Commit Message              | Replaced   | 🟢 Low      | Keyboard shortcuts                                      |
| Auto Rename Tag                  | Replaced   | 🟢 Low      | Native settings                                         |
| Black Formatter                  | Replaced   | 🟢 Low      | Ruff                                                    |
| Cline                            | Replaced   | 🟡 Medium   | Claude Code                                             |
| Cody                             | Replaced   | 🔴 High     | Claude Code                                             |
| Color Highlight                  | Replaced   | 🟢 Low      | Native settings                                         |
| Continue                         | Replaced   | 🔴 High     | Claude Code                                             |
| isort                            | Replaced   | 🟢 Low      | Ruff                                                    |
| Markdown Preview Mermaid Support | Replaced   | 🟢 Low      | Built-in preview (VS Code 1.151, VSCodium 1.143)        |
| Material Icon Theme              | Replaced   | 🟢 Low      | Native settings                                         |
| Python Environments              | Replaced   | 🟡 Medium   | Python. It finds environments itself by default         |
| GitHub Copilot                   | Deprecated | 🟢 Low      | Not available on VSCodium                               |
| IntelliCode                      | Deprecated | 🔴 High     | Not available on VSCodium                               |
| Minify                           | Deprecated | 🟡 Medium   | Not available on VSCodium                               |
| Python Environment Manager       | Deprecated | 🟡 Medium   | Replaced by Python                                      |
| Smart Column Indenter            | Deprecated | 🟢 Low      | Not available on VSCodium                               |

---

## Update an Existing Machine

This is the current procedure. Git history holds the earlier change notes. On VSCodium, type `codium` in place of `code`.

1. From the repo root, run `bash src/check-sync.sh`.
2. For each `not installed` line, run `code --install-extension ID`.
3. For each `settings` line, copy that key from [settings.json](settings-vscode/settings.json) into your user `settings.json`.
4. Remove the extensions that this setup no longer uses. An error for an absent extension is safe to ignore.

   ```bash
   for id in ms-python.black-formatter ms-python.isort saoudrizwan.claude-dev \
     Dart-Code.flutter Dart-Code.dart-code ms-python.vscode-python-envs ms-python.vscode-pylance; do
     code --uninstall-extension "$id"
   done
   ```

5. If no project on the machine uses Tailwind CSS or Django, remove `bradlc.vscode-tailwindcss` and `batisteo.vscode-django`.
6. For each `stale key` line, delete those keys from your user `settings.json`. The script reports `black-formatter.*`, `isort.*`, `python.analysis.*` and `tailwindCSS.*` only when the extension that owns them is not installed. It does not report other extra keys.

Notes:

- Remove `bierner.markdown-mermaid` only when `code --version` prints 1.143 or later. The Markdown preview then shows Mermaid without it (seen in VSCodium 1.143 and VS Code 1.151). An older editor may not have the built-in preview.
- The Python extension installs Pylance and Python Environments with it. After a new install, repeat step 4 for them.
- Keep any of these extensions if a project on the machine needs it. The script then lists it as `not in the list`, for information only. If you keep Pylance, keep its `python.analysis.*` keys.
- Each ID in [extensions.txt](settings-vscode/extensions.txt) was in the store of its editor on 2026-12-24.

If `code --install-extension` fails with `self signed certificate in certificate chain`, a proxy replaces the TLS certificate. Make the command trust the system certificate store. Do not turn off TLS checks.

```bash
NODE_OPTIONS=--use-system-ca code --install-extension charliermarsh.ruff
```

Automatic extension updates are off, so update extensions by hand.

---

## Migration Guides

### Auto Close Tag to Native

```json
{
  "editor.autoClosingBrackets": "always",
  "editor.autoClosingQuotes": "always",
  "editor.autoClosingDelete": "always",
  "html.autoClosingTags": true
}
```

**Benefits**:

- Reduced extension overhead
- Faster performance
- Built-in maintenance

### Auto Rename Tag to Native

```json
{
  "editor.linkedEditing": true
}
```

**Benefits**:

- Better performance
- Native integration
- Reliable updates

### Color Highlight to Native

```json
{
  "editor.colorDecorators": true
}
```

**Benefits**:

- Seamless integration
- Reduced memory usage
- Consistent behavior

### Material Icon Theme to Native

```json
{
  "workbench.iconTheme": "vs-minimal"
}
```

**Benefits**:

- Faster loading
- System integration
- Regular updates

### Auto Commit Message to Custom

```txt
Generate a commit message using Conventional Commits:

1. Type: feat, fix, docs, style, refactor, perf, test, build, ci, chore
2. Format: <type>[scope]: <description>
3. First line: max 50 characters
4. Body: wrap at 72 characters

Example:
feat(user-auth): add password reset functionality
Implement reset API, email template, and form component
Closes #123
```

---

## Troubleshooting Guide

### General Issues

1. Extension Not Loading

   - Clear VSCode cache
   - Reload window
   - Reinstall extension
   - Check compatibility

2. Performance Problems

   - Disable unused extensions
   - Monitor memory usage
   - Update extensions
   - Clear workspace cache

3. Configuration Conflicts

   - Check settings.json
   - Review workspace settings
   - Disable conflicting extensions
   - Reset to defaults

### Extension-Specific Solutions

1. Python Tools

   - Verify Python installation
   - Check interpreter settings
   - Update language server
   - Validate workspace trust

2. JavaScript/TypeScript Tools

   - Clear TypeScript server
   - Update npm packages
   - Check jsconfig.json
   - Verify node version

3. Formatting Tools

   - Check formatter config
   - Validate file associations
   - Review workspace settings
   - Update language servers

---

## Best Practices

1. Extension Management

   - Regular cleanup
   - Performance monitoring
   - Update scheduling
   - Conflict resolution

2. Configuration

   - Use workspace settings
   - Document overrides
   - Version control settings
   - Regular backups

3. Performance

   - Minimal active extensions
   - Regular maintenance
   - Profile monitoring
   - Cache management

---

### EditorConfig and Prettier Usage

When using an `.editorconfig` file, it is essential to also use a `.prettierrc` file together to avoid conflicts in
formatting. The `.prettierrc` file should follow this structure:

```json
{
  "editorconfig": true,
  "trailingComma": "all",
  "printWidth": 120,
  "singleQuote": true,
  "semi": false
}
```

**Note:** Once a local configuration file (e.g., `.prettierrc` or `.editorconfig`) is detected, VS Code's own formatting
settings will not be applied.

---

## ESLint Extension Setup and Configuration

To include ESLint in your project, follow these installation and configuration instructions:

1\. Add the following dev-dependencies to your `package.json`:

```json
"eslint": "^8.36.0",
"@typescript-eslint/eslint-plugin": "^5.56.0",
"eslint-config-prettier": "^8.8.0",
"eslint-config-standard-with-typescript": "^34.0.1",
"eslint-plugin-import": "^2.27.5",
"eslint-plugin-n": "^15.6.1",
"eslint-plugin-prettier": "^4.2.1",
"eslint-plugin-promise": "^6.1.1",
"eslint-plugin-react": "^7.32.2",
"prettier": "^2.8.7"
```

2\. This setup works only for the ESLint legacy configuration.

3\. Create a `.eslintrc.js` file in the root of your project with the following content:

```js
module.exports = {
  root: true,
  parser: '@typescript-eslint/parser',
  env: {
    browser: true,
    es2021: true,
    node: true
  },
  plugins: ['react', 'prettier', '@typescript-eslint'],
  extends: [
    'eslint:recommended',
    'plugin:@typescript-eslint/recommended',
    'plugin:react/recommended',
    'plugin:prettier/recommended'
  ],
  overrides: [],
  parserOptions: {
    ecmaVersion: 'latest',
    sourceType: 'module'
  },
  settings: {
    react: {
      version: 'detect'
    }
  },
  ignorePatterns: ['node_modules/', '_explicacoes/'],
  rules: {
    '@typescript-eslint/no-unused-vars': 'off'
  }
}
```

4\. The `rules` section is fully customizable to fit your project's needs.

5\. As a good practice, include the following scripts in your `package.json`:

```json
"lint": "eslint ./**/*.{js,jsx,ts,tsx}",
"lint:fix": "npm run lint -- --fix",
```

---

## Additional Resources

- [VSCode Documentation](https://code.visualstudio.com/docs)
- [Extension API](https://code.visualstudio.com/api)
- [Performance Issues](https://code.visualstudio.com/docs/supporting/troubleshoot-performance)
- [Settings Reference](https://code.visualstudio.com/docs/getstarted/settings)
