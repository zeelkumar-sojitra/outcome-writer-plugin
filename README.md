# Outcome Writer

**Turn a rough requirement into a clear ticket your team can build, without any back and forth.**

You tell it what you need, in your own words and in any language. It asks you a few short questions, only about things nobody else can decide for you. Then it gives you finished text to copy and paste into your tool.

It never creates files and never pushes anything anywhere. You stay in control.

See it in action (pictures and 16 sample chats): https://claude.ai/artifact/MBarDurhTMbzG4Eozsx28p

---

## Who is it for?

- **PMs and BAs**: turn a client email, meeting notes or a one-line idea into a proper ticket.
- **Developers**: the same, and inside a project it also reads the code (read only) so it asks fewer questions.
- **Team leads**: paste an existing ticket and ask "is this clear enough?"

You do not need to know anything about code.

---

## Step 1: Pick the tool you use

| I use | Go to |
|---|---|
| **Claude Code** (in VS Code or the terminal) | [Option A](#option-a-claude-code) |
| **Claude chat** (claude.ai) or the **Claude desktop app** | [Option B](#option-b-claude-chat-or-the-desktop-app) |
| **ChatGPT** | [Option C](#option-c-chatgpt) |

Not sure? If you type commands or use VS Code with Claude, it is Option A. If you just chat in a browser, it is Option B.

---

## Option A: Claude Code

**Before you start:** you need permission to open this GitHub repository (ask your team lead), and you must be signed in to GitHub on your computer. If you are not, open a terminal and run `gh auth login`, then follow the screen.

**Install (once per computer):** type these two lines in Claude Code, one at a time.

```
/plugin marketplace add zeelkumar-sojitra/outcome-writer-plugin
/plugin install outcome-writer@sarvadhi-tools
```

**First use:** in Claude Code, just write what you want, for example:

> Write an outcome: managers should be able to download the orders list as CSV.

Every time you start, it checks that a small tool called **OpenSpec** is installed.

- **Already installed:** it carries on silently. You will not notice the check.
- **Not installed:** it stops and shows you the install commands. It runs one **only after you say yes**. Pick the one for your computer:
  - Mac or Linux (easiest): `curl -fsSL https://openspec.dev/cli/install.sh | sh`
  - Windows (PowerShell): `irm https://openspec.dev/cli/install.ps1 | iex`
  - Other (needs Node.js 22.20 or newer): `npm install -g @fission-ai/openspec@latest`

  After installing, it checks again and then starts on your ticket.

**Bonus:** if you open a project folder first, it also reads the project's code (it cannot change anything) so it can skip questions the code already answers.

**Get updates:** `/plugin marketplace update sarvadhi-tools`

---

## Option B: Claude chat or the desktop app

1. Get the file **`downloads/outcome-writer.zip`** from this repository. On GitHub: open the `downloads` folder, click `outcome-writer.zip`, then click the download button (the small down-arrow on the right).
2. In Claude, open **Settings**, then **Capabilities**, then **Skills**.
3. Click upload and choose the zip.
4. Start a new chat and write what you need, for example: "Make an outcome for this: ..."

Claude chat cannot open your project, so it works from what you type or paste. That is fine: you never need code. There is nothing else to install.

---

## Option C: ChatGPT

This is a one-time setup for whoever creates the shared "Outcome Writer" assistant. Everyone else just opens it.

1. In ChatGPT, go to **Explore GPTs**, then **Create**, then the **Configure** tab.
2. **Name:** Outcome Writer.
3. **Instructions:** open `chatgpt/instructions.md` in this repository and paste **all** of it. (It is under ChatGPT's 8,000-character limit.)
4. **Knowledge:** upload `chatgpt/template-and-example.md`.
5. Turn **off** Web search, Canvas and Code Interpreter. This assistant should only reply with text.
6. Share it with **"Only people with a link"**, or invite your teammates. Do not make it public.

ChatGPT cannot open your project, so it works from what you type or paste. There is nothing to install.

---

## How to use it (all tools)

1. **Say what you need.** In your own words, in any language (Hindi, Hinglish, English). You can paste a client email, meeting notes or a screenshot. Code is never needed.
2. **Answer its questions.** It asks at most 7, each with a recommended answer. Reply in whichever way is easiest:
   - `1-A, 2-B` to pick the letters
   - `1-A, 2: Admin only` to write your own answer
   - `go` if you are short on time. It uses all its recommended answers.
3. **Check the "Assumptions" list.** If it filled something in for you, it shows the list first. Fix anything wrong before you paste.
4. **Copy and paste.** Copy the **Outcome name** and the **Description** into your ticket tool.
5. **Attach files** if the last line asks you to.

### What it does for you

- Reads everything you gave it, and does not ask about things you already said
- Asks only what only you can decide (who is allowed, money, exact wording)
- If you give it a vague idea, asks one question at a time
- If you give it several features at once, offers to split them into separate tickets
- Never guesses about money, tax, deleting data or emailing real customers

### What it never does

- Ask you for code
- Create, edit or push any file
- Put file or function names into the ticket
- Read secret files such as `.env` (in Claude Code)

---

## Common problems

**"I can't install it in Claude Code" or it says the repository was not found**
You probably do not have access yet. Ask your team lead to add you to the GitHub repository, then run `gh auth login` again.

**It stopped and asked me to install OpenSpec**
That is normal if OpenSpec is missing on your computer. Say yes to the command for your computer. If the install fails, it will show you what went wrong. Claude chat and ChatGPT never ask for this.

**It asks me too many questions**
Reply `go`. It will use its recommended answers and list what it assumed.

**It wrote something wrong**
Tell it in the chat ("the file name should be reports.csv") and it will fix the text. Nothing has been saved anywhere, so there is nothing to undo.

**I want it to save the ticket for me**
It will not. It only gives you text. Paste it where you want it.

**I want a hard guarantee it cannot change my project (Claude Code)**
It only reads by design, but you can lock it. Put this in the project's `.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["Edit", "Write", "Read(./.env)", "Read(./.env.*)"]
  }
}
```

---

## For whoever maintains this repository

Everything below is for the person who changes the skill. Users can ignore it.

- The skill lives in `plugins/outcome-writer/skills/outcome-writer/`. Edit `SKILL.md` and `references/template-and-example.md` there.
- After any change, rebuild the two other copies and then check everything:
  ```
  bash scripts/build-chatgpt.sh   # refreshes chatgpt/ (the ChatGPT files)
  bash scripts/build-zip.sh       # refreshes downloads/outcome-writer.zip
  bash scripts/check.sh           # must print: OK: all checks passed
  ```
  The checker fails if the ChatGPT files or the zip fall behind the skill, or if the ChatGPT instructions pass 8,000 characters.
- Sample test runs are described in `tests/scenarios.md` and recorded in `tests/results.md`. Run them with `bash tests/run-scenarios.sh` (needs the `claude` and `openspec` commands).
- Not yet tested: the Windows install option, an install that succeeds and then continues, and real ChatGPT behaviour.
- OpenSpec (https://openspec.dev) is the source of the "think it through first" method, used under the MIT license. See `THIRD-PARTY-NOTICES.md`.
