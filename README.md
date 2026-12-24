# Top Tools

A curated collection of essential development tools, extensions, and configurations for enhanced productivity.

---

## 🖼️ Latest XKCD Comic

![Latest XKCD Comic](xkcd_scraper/comics/latest_xkcd.jpg)

---

## 📋 Contents

- [🌐 Browser Extensions](src/browser.md) - Productivity and development browser extensions
- [🤖 ClineRules Instructions](src/clinerules.md) - Preset rule files for Cline, which Claude Code now replaces
- [🔗 Favorite Links](/src/fav/) - Curated development resources and links
- [⚙️ JSON Settings](src/settings-vscode/settings.json) - VSCode configuration settings
- [🔧 VSCode Extensions](src/vscode.md) - Essential extensions for VSCode/VSCodium development
- [📌 Git Configuration](src/gitconfig.md) - Git configuration settings and files
- [💻 Installed Windows Programs](src/windows.md) - List of installed Windows programs with links
- [🧠 Claude Code Settings](src/settings-claudecode/README.md) - Shared Claude Code files and how machines keep them in sync
- [🧩 Claude Code Plugins](src/claudecode-plugins.md) - Which plugins to install or remove, with a report for each machine

---

## 🔁 Keep Machines in Sync

In Git Bash, from the repo root:

```bash
bash src/check-sync.sh
```

The script reads only. It lists the shared files, settings and VS Code or VSCodium extensions that differ on the
machine.

In the two `settings.json` files, the script checks only what the repo has. A line that you delete there does not
reach the other machines:

- To remove a shared setting, list its default value in `settings.json` with a comment. Do not delete the key.
- The script cannot see a removed list item or map entry, such as one line of `files.associations`. Say so in the
  commit message, and remove it on each machine by hand.
- To remove the settings of an extension that leaves the list, add its key prefix and extension ID to the `stale key`
  list in `src/check-sync.sh`.
- To remove an extension, take it out of `src/settings-vscode/extensions.txt` and add its ID to the uninstall list in
  `src/vscode.md`.

You can delete a default entry or a `stale key` pair later. First, each machine must report in sync with a clone that
has it.

After you change `src/check-sync.sh`, run `bash src/test-check-sync.sh`. It builds a temporary machine that matches
the repo, breaks it in 14 ways, and checks the report. On Windows it takes from 20 seconds to two minutes. CI runs it
when you push a change to either script, to `src/settings-vscode` or to the Claude `settings.json`. The test takes its
values from those files, so a changed value does not fail it. A line that the script cannot parse does.

---

## 🚀 Quick Start

### VSCode Setup

1. Install [VSCodium](https://vscodium.com/) or VSCode
2. Review the [active extensions list](src/vscode.md#active-extensions)
3. Apply the [JSON settings](src/settings-vscode/settings.json) to your editor
4. Configure native alternatives for replaced extensions
5. Remove any deprecated extensions
6. Verify extension compatibility

### Browser Setup

1. Install the recommended [browser extensions](src/browser.md)
2. Configure extension settings for optimal workflow
3. Import development bookmarks from [fav.html](/src/fav/pvt-fav.html)
4. Test extension functionality and performance

### Performance Optimization

- Enable only necessary extensions
- Use native features when available
- Configure automatic garbage collection
- Monitor extension resource usage
- Regular cleanup of unused extensions

---

## 📊 Extension Status

VSCode extensions are categorized as follows:

### Active

- Currently recommended and in use
- Regularly tested and validated
- Performance impact assessed
- Security requirements met

### Replaced

- Superseded by native features or better alternatives
- Migration guides available
- Configuration examples for native alternatives
- Performance comparison documentation

### Deprecated

- No longer available or maintained
- Security or compatibility issues
- Better alternatives available
- Removal recommended

---

## 📚 Memory Bank

The project uses a Memory Bank system for comprehensive documentation:

### Structure

- `projectbrief.md` - Core project requirements and scope
- `productContext.md` - Purpose and user experience goals
- `systemPatterns.md` - Architecture and design patterns
- `techContext.md` - Technical environment and tools
- `activeContext.md` - Current focus and recent changes
- `progress.md` - Project status and evolution

### Purpose

- Maintain consistent documentation
- Track project evolution
- Document technical decisions
- Guide future development
- Ensure knowledge persistence

---

## 🔄 Updates

This repository is regularly updated to reflect:

- Latest tool recommendations
- Configuration optimizations
- Native feature alternatives
- Performance improvements
- Security considerations

---

## 📝 Contributing

We welcome contributions to improve this toolset:

### Guidelines

1. Review the Memory Bank documentation
2. Test tools and configurations thoroughly
3. Document performance impacts
4. Provide migration guides when replacing tools
5. Update relevant documentation

### Validation Requirements

- Verify tool compatibility
- Test configuration changes
- Check documentation accuracy
- Validate resource links
- Assess performance impact

### Documentation Standards

- Use clear, concise descriptions
- Include setup instructions
- Provide usage examples
- Document known issues
- Maintain consistent formatting

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
