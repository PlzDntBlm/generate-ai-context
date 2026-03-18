# Generate AI Context

A PowerShell script deployed to consolidate an entire git repository into a single text file. Designed to provide comprehensive project context to AI assistants and LLMs.

> ## I suggest using `https://claude-plugins.dev/skills/%40einverne/dotfiles/repomix?utm_source=openai` instead. It's a lot more safe to use.

## Features

- Respects `.gitignore` rules automatically by utilizing `git ls-files`.
- Excludes common binary files (images, executables, archives).
- Omits package lock files (e.g., `package-lock.json`, `yarn.lock`) to prevent context pollution.
- Prepends clear file path delimiters within the output so the AI can distinguish separate files and their directory structure.

## Use Cases

### Bypassing Upload Restrictions
Many web-based AI interfaces (such as ChatGPT or Anthropic's Claude) restrict uploads to single files and do not natively support folder structures. This script flattens the project directory into a unified document that can be directly uploaded or pasted.

### Updating AI Context
When iterating rapidly on a project, regenerating the context file provides a fast way to refresh the AI model's understanding of the repository state. Overwrite the previous context file and provide the AI with the updated snapshot.

### Single-File Archival and Review
Provides a straightforward method for outputting an entire codebase into a readable format for manual review or search operations using standard text editors.

## Prerequisites

- Windows PowerShell (or PowerShell Core).
- `git` must be installed and accessible in the system PATH.
- The target directory must be a valid git repository.

## Usage

The script accepts a mandatory source path and an optional output file path.

### Basic Execution

Provide the path to the target repository. By default, it outputs a `FullProjectContext.txt` file in the current working directory.

```powershell
.\Generate-AI-Context.ps1 -SourcePath "./"
```

### Specifying Output Location

Provide a custom path and filename for the generated context file.

```powershell
.\Generate-AI-Context.ps1 -SourcePath "C:\Path\To\Project" -OutputFile "C:\Exports\ProjectSnapshot.txt"
```

## How It Works

1. Validates the presence of `git`.
2. Uses `git ls-files` to gather a list of tracked and untracked files, deliberately excluding files listed in `.gitignore`.
3. Iterates over the resulting paths.
4. Skips known binary extensions and lock files.
5. Appends the text content of each file into an output string, delineated by the relative file path.
6. Writes the final string to disk using UTF8 encoding.
---

<div align="center">
<img src="./Untitled3.png" alt="Untitled3" width="100"/>
  <br>
  <b>A ChrisChris Experience</b>
</div>
