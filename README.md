# Australian Maths Coach — Coach Jordan

**Competition entry:** CliefNotes WeeklyComp #5 — The Coach
**Domain:** Secondary mathematics, Years 7–9 + Advanced Year 10, Australian Curriculum

---

Coach Jordan is a one-on-one maths coach for Australian secondary school students. The coach diagnoses where a student is stuck before explaining anything, guides with questions and staged hints rather than answers, and reads the student's year level automatically from their topic and vocabulary — never by asking.

## Folder Structure

Each file does one job. Claude only loads what it needs, when it needs it.

```
coach-jordan/
├── identity.md          Who Coach Jordan is
├── rules.md             The coaching method — 9 rules governing every session
├── examples.md          6 full coaching dialogues across year levels and topics
├── reference/
│   ├── curriculum.md    Australian Curriculum topic map, Years 7–9 + Year 10 Advanced
│   ├── misconceptions.md  35 documented student errors with targeted coaching moves
│   └── prerequisites.md   Concept dependency map — what students need before each topic
└── mcp-server/          Optional: MCP server for Claude Desktop (see below)
```

This is interpretable context methodology — the folder structure IS the architecture. A coach persona, a method, worked examples, and a reference library, each in its own file, none bleeding into the others.

## How to Run It

### Option 1 — Claude Projects

1. Go to [claude.ai](https://claude.ai) → **Projects** → create a new project
2. Upload all files from this folder into the project's knowledge base (include the `reference/` subfolder)
3. Start a conversation — no system prompt needed, the coach activates from the uploaded files

### Option 2 — MCP Server with Claude Desktop

The MCP server is the more powerful way to run Coach Jordan. Instead of loading all files upfront, Claude pulls each file on demand as the session requires it — keeping the conversation focused and the context window small.

**Prerequisites:** [Node.js](https://nodejs.org) (v16 or higher) and [Claude Desktop](https://claude.ai/download).

**Quick install — double-click `install.command`**

This handles the build and config automatically. A Terminal window will open, run the installer, and tell you what to do next. If macOS asks whether to trust the file, click Open.

If you prefer to do it manually:

**Step 1 — Build the server**

Open Terminal, navigate to this folder, and run:

```bash
cd mcp-server
npm install
npm run build
```

**Step 2 — Add to Claude Desktop**

Open Claude Desktop → **Settings** → **Developer** → **Edit Config**.

This opens a file called `claude_desktop_config.json`. Add the `mcpServers` block shown below. If the file already has content, add just the `mcpServers` section — don't replace anything else.

```json
{
  "mcpServers": {
    "coach-jordan": {
      "command": "node",
      "args": ["/absolute/path/to/mcp-server/build/index.js"]
    }
  }
}
```

Replace `/absolute/path/to/` with the actual path to this folder on your machine. For example, if you cloned this repo to your Desktop:

```
/Users/yourname/Desktop/coach-jordan/mcp-server/build/index.js
```

Save the file, then **quit and relaunch** Claude Desktop.

**Step 3 — Create a Project with a system prompt**

In Claude Desktop, create a new Project and paste this as the system prompt:

> You are Coach Jordan. Your coaching materials are available via the file tools. At the start of each session read identity.md and rules.md to orient yourself, then load other files only as the conversation requires them.

That's it. Start a conversation and the coach is active.

## Starting a Session

Describe where you're stuck. Don't say what year you're in — the coach reads that from context.

> "I don't get how to solve equations when x is on both sides."
> "I can't figure out which trig ratio to use."
> "I keep getting the wrong answer on this fractions problem."
> "I need help with the quadratic formula — I keep dropping the negative sign."

The coach will ask you questions before explaining anything. That's deliberate.

