import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

/**
 * ClickUp guard: gates the tools of the ClickUp MCP server.
 *
 * Pi registers MCP tools as mcp__<server>__<tool>. With the server named
 * "clickup" in mcp.json, ClickUp's tools arrive as mcp__clickup__clickup_get_task
 * and so on. Every MCP call, including calls made from codemode scripts, goes
 * through the tool_call event, so this handler sees all of them.
 *
 *   Reads and comments              -> allowed
 *   Delete / merge / remove-from-list -> always blocked (do these in ClickUp yourself)
 *   Every other write               -> asks you first; blocked when there is no UI
 *                                      (pi -p, --mode json)
 *
 * Unknown tool names fall into "asks you first", so new ClickUp tools are
 * gated by default.
 */

const CLICKUP_TOOL = /^mcp__clickup__/i;

const ALLOW: RegExp[] = [
  /^(clickup_)?(get|search|filter|list|find|resolve|download)(_|$)/,
  /^(clickup_)?create_(task_)?comment$/,
];

const BLOCK: RegExp[] = [/delete/, /merge/, /remove_task_from_list/];

function preview(input: unknown): string {
  try {
    const text = JSON.stringify(input, null, 2) ?? "";
    return text.length > 1200 ? `${text.slice(0, 1200)}\n…` : text;
  } catch {
    return "(input not shown)";
  }
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    if (!CLICKUP_TOOL.test(event.toolName)) return;

    const tool = event.toolName.replace(CLICKUP_TOOL, "").toLowerCase();

    if (BLOCK.some((re) => re.test(tool))) {
      return {
        block: true,
        reason: `ClickUp guard: "${tool}" is never run by the agent. Ask the user to do it in ClickUp.`,
      };
    }

    if (ALLOW.some((re) => re.test(tool))) return;

    if (!ctx.hasUI) {
      return {
        block: true,
        reason: `ClickUp guard: "${tool}" changes ClickUp and there is no one to confirm it in this mode.`,
      };
    }

    const ok = await ctx.ui.confirm(
      "ClickUp change",
      `Allow the agent to run ${tool}?\n\n${preview(event.input)}`,
    );
    if (!ok) {
      return { block: true, reason: `ClickUp guard: the user declined "${tool}".` };
    }
  });
}
