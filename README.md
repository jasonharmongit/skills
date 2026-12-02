# skills

a directory of Jason's personal, public skills.

these are generally pretty specific to how I work--within my org's repo structure and using Grok Build. but I hope there might still be some good things you can learn and apply to your own skills library!

Active skills live under `skills/`. Older ones live under `archived-skills/` (see that README).

## list skills

~~~bash
# active only
npx skills add jasonharmongit/skills --list

# active + archived
npx skills add jasonharmongit/skills --list --full-depth
~~~

## install a single skill

~~~bash
npx skills add jasonharmongit/skills --skill <skill-name> -a <agent> -g -y
~~~

Use `--full-depth` when installing a skill under `archived-skills/` if the CLI does not find it by name.

## install all active skills

~~~bash
npx skills add jasonharmongit/skills --skill '*' -a <agent> -g -y
~~~

## install all skills (active + archived)

~~~bash
npx skills add jasonharmongit/skills --skill '*' -a <agent> -g -y --full-depth
~~~

`archived-skills/` is not a default scan path; `--full-depth` is required to include those skills in a wildcard install.

This installs under the proper `.<agent>` directory in your home directory. In practice that is often `.agents`.

valid agents list:

~~~
amp, antigravity, augment, bob, claude-code, openclaw, cline, codebuddy, codex, command-code, continue, cortex, crush, cursor, deepagents, droid, firebender, gemini-cli, github-copilot, goose, junie, iflow-cli, kilo, kimi-cli, kiro-cli, kode, mcpjam, mistral-vibe, mux, opencode, openhands, pi, qoder, qwen-code, replit, roo, trae, trae-cn, warp, windsurf, zencoder, neovate, pochi, adal, universal
~~~