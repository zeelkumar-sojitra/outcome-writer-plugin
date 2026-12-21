# outcome-writer

Turns a rough requirement (client message, meeting notes, a screenshot, a few lines in any language)
into one clear, buildable Outcome. It thinks the requirement through, asks short questions only about
decisions you must make, and ends with text you copy and paste. It never creates files and never
pushes anything.

## Install in Claude Code

This repository is private, so you need read access to it on GitHub and to be signed in to GitHub on
your machine (`gh auth login`).

```
/plugin marketplace add zeelkumar-sojitra/outcome-writer-plugin
/plugin install outcome-writer@sarvadhi-tools
```

Update later with `/plugin marketplace update sarvadhi-tools`.

## Install in Claude chat or the desktop app

1. Download `downloads/outcome-writer.zip` from this repository (rebuild it with `bash scripts/build-zip.sh` after any change to the skill).
2. Open Settings, then Capabilities, then Skills, and upload the zip.

## Before first use (Claude Code only)

Claude Code needs OpenSpec installed. The skill checks with `openspec --version`. If OpenSpec is
missing it stops, offers the install options, and runs one only after you say yes:

- macOS or Linux (no Node.js needed): `curl -fsSL https://openspec.dev/cli/install.sh | sh`
- Windows (PowerShell): `irm https://openspec.dev/cli/install.ps1 | iex`
- npm (needs Node.js 22.20 or newer): `npm install -g @fission-ai/openspec@latest`

Claude chat and the desktop app cannot run commands, so they skip this check. OpenSpec is only
checked for; the explore method and the Outcome template are built into the skill.
OpenSpec: https://openspec.dev and https://github.com/Fission-AI/OpenSpec (MIT, see
THIRD-PARTY-NOTICES.md).

## Set up in ChatGPT (Custom GPT)

The files are in `chatgpt/` and are generated from the Claude skill (`bash scripts/build-chatgpt.sh`),
so both stay in step. ChatGPT cannot run commands or open a project, so there is no OpenSpec check and no
code reading: it works from what the writer types or uploads.

1. ChatGPT, Explore GPTs, Create. Open the Configure tab.
2. Name: `Outcome Writer`. Instructions: paste all of `chatgpt/instructions.md` (it is under the
   8,000-character limit).
3. Knowledge: upload `chatgpt/template-and-example.md`.
4. Turn off Web search, Canvas and Code Interpreter (the GPT must only reply with text).
5. Share with "Only people with a link" or invite your teammates. Do not publish it publicly.

## Use it

1. Explain the requirement in the chat in your own words, in any language. Pasting mails, notes,
   screenshots or code is optional. Inside a project, Claude Code also reads the related code
   (read only) so it can ask better questions.
2. Answer its questions as "1-A, 2-B, 3: Admin only", or reply **go** to accept its recommended options.
3. Check the **Assumptions** list, then copy the **Outcome name** and **Description** into your tool.
4. Attach any files listed under References.

## Optional: lock a project down

The skill only reads, but this makes it a rule for the whole project. Put it in the project's
`.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["Edit", "Write", "Read(./.env)", "Read(./.env.*)"]
  }
}
```

## Develop

`bash scripts/check.sh` validates the repository (including the ChatGPT files). `bash tests/run-scenarios.sh` runs the scenario
checks described in `tests/scenarios.md`.
