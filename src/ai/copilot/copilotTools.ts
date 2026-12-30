import type { AiToolDefinition } from '../types.js';
import {
  DOCUMENT_ACTION_TOOL_DEFINITIONS,
  executeDocumentActionTool,
} from './tools/documentActionTools.js';
import { executeJobActionTool, JOB_ACTION_TOOL_DEFINITIONS } from './tools/jobActionTools.js';
import { ALLOWED_NAV_ROUTES, type CopilotExecutionContext } from './tools/sharedToolHelpers.js';
import {
  executeWorkspaceReadTool,
  WORKSPACE_READ_TOOL_DEFINITIONS,
} from './tools/workspaceReadTools.js';

export { ALLOWED_NAV_ROUTES, type CopilotExecutionContext };

export const COPILOT_TOOL_DEFINITIONS: AiToolDefinition[] = [
  ...WORKSPACE_READ_TOOL_DEFINITIONS,
  ...DOCUMENT_ACTION_TOOL_DEFINITIONS,
  ...JOB_ACTION_TOOL_DEFINITIONS,
];

export async function executeCopilotTool(
  ctx: CopilotExecutionContext,
  toolName: string,
  rawArgs: Record<string, unknown>,
  options?: { allowDestructiveWithConfirmFlag?: boolean },
): Promise<Record<string, unknown>> {
  const readResult = await executeWorkspaceReadTool(ctx, toolName, rawArgs);
  if (readResult !== null) return readResult;

  const docResult = await executeDocumentActionTool(ctx, toolName, rawArgs, options);
  if (docResult !== null) return docResult;

  const jobResult = await executeJobActionTool(ctx, toolName, rawArgs, options);
  if (jobResult !== null) return jobResult;

  return { error: `Unknown copilot tool "${toolName}".` };
}
