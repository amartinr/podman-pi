## Tool calling
- Prefer the usage of internal tools before using local commands

## Exploring unknown codebases
1. **Start with `ls`** - list the current directory to see what is at the top level
2. **Look for documentation** - check for the presence of README files and documentation folders and process its contents
3. **Check project config** - peek at package.json, requirements.txt, Cargo.toml, etc. to understand tech stack and dependencies

## Large files: grep - read blocks
When you look for specific code inside a large file:

1. **Grep first** - `grep -n "pattern" file.ts` to get line numbers
2. **Read only blocks** - `read offset=N limit=20` for each group of matches
3. **Never read large files entirely** without first confirming which lines you need
