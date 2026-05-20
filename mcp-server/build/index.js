import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { z } from "zod";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";
const __dirname = path.dirname(fileURLToPath(import.meta.url));
// Default: coach folder is the parent of mcp-server/ (i.e. WeeklyComp#5/)
// Override with COACH_FOLDER env var if cloned elsewhere
const COACH_FOLDER = path.resolve(process.env.COACH_FOLDER ?? path.join(__dirname, "../../"));
const server = new McpServer({
    name: "coach-jordan",
    version: "1.0.0",
});
function listMarkdownFiles(dir, base = dir) {
    const results = [];
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        if (entry.name.startsWith("."))
            continue;
        const full = path.join(dir, entry.name);
        if (entry.isDirectory() && entry.name !== "node_modules" && entry.name !== "mcp-server") {
            results.push(...listMarkdownFiles(full, base));
        }
        else if (entry.isFile() && entry.name.endsWith(".md")) {
            results.push(path.relative(base, full));
        }
    }
    return results;
}
server.registerTool("list_files", {
    description: "List all coaching material files in the Coach Jordan folder. " +
        "Call this at the start of a session to see what resources are available before reading any of them.",
    inputSchema: {},
}, async () => {
    const files = listMarkdownFiles(COACH_FOLDER);
    return {
        content: [
            {
                type: "text",
                text: `Available coaching files:\n${files.map((f) => `  ${f}`).join("\n")}`,
            },
        ],
    };
});
server.registerTool("read_file", {
    description: "Read a specific coaching material file. " +
        "Load identity.md to understand your role, rules.md for the coaching method, " +
        "examples.md for reference dialogues, and reference/ files when you need the " +
        "curriculum map, prerequisite graph, or misconception catalogue.",
    inputSchema: {
        file_path: z
            .string()
            .describe("Relative path to the file, e.g. 'identity.md' or 'reference/prerequisites.md'"),
    },
}, async ({ file_path }) => {
    const resolved = path.resolve(COACH_FOLDER, file_path);
    // Prevent path traversal outside the coach folder
    if (!resolved.startsWith(path.resolve(COACH_FOLDER) + path.sep) &&
        resolved !== path.resolve(COACH_FOLDER)) {
        return {
            content: [{ type: "text", text: `Error: path '${file_path}' is outside the coach folder` }],
            isError: true,
        };
    }
    if (!fs.existsSync(resolved)) {
        return {
            content: [{ type: "text", text: `Error: file not found: ${file_path}` }],
            isError: true,
        };
    }
    const content = fs.readFileSync(resolved, "utf-8");
    return {
        content: [{ type: "text", text: content }],
    };
});
async function main() {
    const transport = new StdioServerTransport();
    await server.connect(transport);
    console.error(`Coach Jordan MCP server running (coach folder: ${COACH_FOLDER})`);
}
main().catch((error) => {
    console.error("Fatal error:", error);
    process.exit(1);
});
