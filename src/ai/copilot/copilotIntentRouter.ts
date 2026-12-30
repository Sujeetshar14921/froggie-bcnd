import type { CopilotExecutionContext } from './tools/sharedToolHelpers.js';
import { executeCopilotTool } from './copilotTools.js';

export interface FastIntentResult {
  reply: string;
  toolsUsed: string[];
}

const ACTION_VERBS_REGEX =
  /\b(open|go\s*to|show|launch|take\s*me\s*to|navigate|switch\s*to|start|begin|kholo|khol|dikhao|chalo|jao|le\s*chalo|shuru\s*karo|start\s*karo)\b/i;

const QUESTION_ONLY_REGEX =
  /^(what\s+is|how\s+does|how\s+to|explain|tell\s+me\s+about|kya\s+hai|kaise\s+kaam)/i;

/**
 * Deterministic <15ms fast-path router for direct app control commands in English & Hinglish:
 * navigation, Studio file/folder management, compile PDF, interview launch, and theme switching.
 */
export async function tryFastPathIntent(
  ctx: CopilotExecutionContext,
  rawMessage: string,
): Promise<FastIntentResult | null> {
  const msg = rawMessage.trim();
  const lower = msg.toLowerCase();

  if (!msg || msg.length > 130 || QUESTION_ONLY_REGEX.test(lower)) {
    return null;
  }

  // 1. Theme switches
  if (/\b(dark\s*(mode|theme)|night\s*mode)\b/i.test(lower) && /\b(on|enable|use|switch|lagao|karo|set)\b/i.test(lower)) {
    await executeCopilotTool(ctx, 'set_app_theme', { theme: 'dark' });
    return {
      reply: 'Switched to Dark mode!',
      toolsUsed: ['set_app_theme'],
    };
  }
  if (/\b(light\s*(mode|theme)|day\s*mode)\b/i.test(lower) && /\b(on|enable|use|switch|lagao|karo|set)\b/i.test(lower)) {
    await executeCopilotTool(ctx, 'set_app_theme', { theme: 'light' });
    return {
      reply: 'Switched to Light mode!',
      toolsUsed: ['set_app_theme'],
    };
  }

  // 2. Compile Resume PDF inside Studio
  if (
    /^(?:please\s+)?(?:compile|build\s*pdf|refresh\s*preview)\b/i.test(lower) ||
    (/\b(compile|build)\b/i.test(lower) && /\b(resume|latex|pdf|karo|do|now|preview)\b/i.test(lower))
  ) {
    await executeCopilotTool(ctx, 'compile_resume', {});
    return {
      reply: 'Compiling your LaTeX PDF right now!',
      toolsUsed: ['compile_resume'],
    };
  }

  // 3. Studio File & Folder Create / Rename / Delete / Title Rename
  const createFolderMatch = msg.match(
    /(?:create|add|make|new)\s+(?:a\s+)?folder\s+(?:named\s+)?["']?([a-zA-Z0-9_./-]+)["']?/i,
  );
  if (createFolderMatch) {
    const folderPath = createFolderMatch[1];
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'create_folder',
      path: folderPath,
    });
    return {
      reply: `Created folder "${folderPath}" in Studio!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const createFileMatch = msg.match(
    /(?:create|add|make|new)\s+(?:a\s+)?file\s+(?:named\s+)?["']?([a-zA-Z0-9_./-]+)["']?/i,
  );
  if (createFileMatch) {
    const filePath = createFileMatch[1];
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'create_file',
      path: filePath,
      includeInMain: true,
    });
    return {
      reply: `Created "${filePath}" in Studio and included it cleanly!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const stripPreamble = (raw: string) =>
    raw
      .trim()
      .replace(/[.?!,;]+$/g, '')
      .replace(/^(?:please|can\s+you|hey\s+froggie|froggie)[,\s]+/i, '')
      .replace(/^(?:in\s+)?(?:the\s+)?(?:resume\s+)?studio\s*(?:me|mein|in)?[,:\s]+/i, '')
      .trim();

  const cleanedMsg = stripPreamble(msg);

  // Open Folder or File in Studio (handles both "open file X", "open skills.tex", "open folder Y", "X kholo")
  const openFolderMatch =
    cleanedMsg.match(/^(?:open|expand|show)\s+(?:the\s+)?folder\s+["']?([^"']+?)["']?$/i) ??
    cleanedMsg.match(/^(.+?)\s+folder\s+(?:ko\s+)?(?:open|kholo|khol|dikhao)(?:\s+(?:karo|kardo))?$/i);
  if (openFolderMatch) {
    const folderPath = openFolderMatch[1].trim();
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'open_folder',
      path: folderPath,
    });
    return {
      reply: `Opened folder "${folderPath}" in Studio!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const openFileMatch =
    cleanedMsg.match(/^(?:open|switch\s+to|edit|show)\s+(?:the\s+)?file\s+["']?([^"']+?)["']?$/i) ??
    cleanedMsg.match(/^(?:open|edit|show)\s+["']?([a-zA-Z0-9_./-]+\.(?:tex|ltx|cls|sty|bib|png|jpe?g|webp|svg))["']?$/i) ??
    cleanedMsg.match(/^["']?([a-zA-Z0-9_./-]+\.(?:tex|ltx|cls|sty|bib|png|jpe?g|webp|svg))["']?\s+(?:ko\s+)?(?:open|kholo|khol)(?:\s+(?:karo|kardo))?$/i);
  if (openFileMatch) {
    const filePath = openFileMatch[1].trim();
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'open_file',
      path: filePath,
    });
    return {
      reply: `Opened "${filePath}" in Studio!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const renameFolderMatch =
    cleanedMsg.match(
      /^rename\s+(?:the\s+)?folder\s+["']?([a-zA-Z0-9_. /-]+?)["']?\s+(?:to|as|into|with)\s+["']?([a-zA-Z0-9_. /-]+?)["']?$/i,
    ) ??
    cleanedMsg.match(
      /^(.+?)\s+folder\s+(?:ko|ka\s+naa?m(?:\s+badal\s*k(?:e|ar))?)\s+(.+?)\s+(?:rename(?:\s+karo)?|rakh\s*do|kar\s*do|kardo)$/i,
    );
  if (renameFolderMatch) {
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'rename_folder',
      path: renameFolderMatch[1].trim(),
      newPath: renameFolderMatch[2].trim(),
    });
    return {
      reply: `Renamed folder "${renameFolderMatch[1].trim()}" to "${renameFolderMatch[2].trim()}"!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const renameFileMatch =
    cleanedMsg.match(
      /^rename\s+(?:the\s+)?file\s+["']?([a-zA-Z0-9_. /-]+?)["']?\s+(?:to|as|into|with)\s+["']?([a-zA-Z0-9_. /-]+?)["']?$/i,
    ) ??
    cleanedMsg.match(
      /^rename\s+["']?([a-zA-Z0-9_./-]+\.[a-z0-9]+)["']?\s+(?:to|as|into|with)\s+["']?([a-zA-Z0-9_./-]+)["']?$/i,
    ) ??
    cleanedMsg.match(
      /^(.+?)\s+(?:file\s+)?(?:ko|ka\s+naa?m(?:\s+badal\s*k(?:e|ar))?)\s+(.+?)\s+(?:rename(?:\s+karo)?|rakh\s*do|kar\s*do|kardo)$/i,
    );
  if (renameFileMatch) {
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'rename_file',
      path: renameFileMatch[1].trim(),
      newPath: renameFileMatch[2].trim(),
    });
    return {
      reply: `Renamed file "${renameFileMatch[1].trim()}" to "${renameFileMatch[2].trim()}"!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const renameTitleMatch = msg.match(
    /rename\s+(?:this\s+)?(?:resume|document|title)\s+(?:to|as)\s+["']?([a-zA-Z0-9_. -]+)["']?/i,
  );
  if (renameTitleMatch) {
    const newTitle = renameTitleMatch[1].trim();
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'rename_title',
      path: newTitle,
      newPath: newTitle,
    });
    return {
      reply: `Renamed document title to "${newTitle}"!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const deleteFolderMatch = msg.match(
    /(?:delete|remove)\s+(?:the\s+)?folder\s+["']?([a-zA-Z0-9_./-]+)["']?/i,
  );
  if (deleteFolderMatch) {
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'delete_folder',
      path: deleteFolderMatch[1],
    });
    return {
      reply: `Deleted folder "${deleteFolderMatch[1]}" from Studio!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  const deleteFileMatch = msg.match(
    /(?:delete|remove)\s+(?:the\s+)?file\s+["']?([a-zA-Z0-9_./-]+)["']?/i,
  );
  if (deleteFileMatch) {
    await executeCopilotTool(ctx, 'manage_studio_files', {
      op: 'delete_file',
      path: deleteFileMatch[1],
    });
    return {
      reply: `Deleted file "${deleteFileMatch[1]}" from Studio!`,
      toolsUsed: ['manage_studio_files'],
    };
  }

  // 4. Start AI Mock Interview immediately (with autostart=1!)
  if (
    /\b(start|begin|launch|shuru|take|play)\b.*\b(mock\s*)?interview(er)?\b/i.test(lower) ||
    /\b(mock\s*)?interview\b.*\b(start|begin|shuru|karo|kholo)\b/i.test(lower)
  ) {
    const out = await executeCopilotTool(ctx, 'start_ai_interview', { autoStart: true });
    const roleLabel = typeof out.targetRole === 'string' && out.targetRole ? ` for ${out.targetRole}` : '';
    const resumeLabel = typeof out.resumeTitle === 'string' && out.resumeTitle ? ` using ${out.resumeTitle}` : '';
    return {
      reply: `Launching your AI Mock Interview${roleLabel}${resumeLabel} right now!`,
      toolsUsed: ['start_ai_interview'],
    };
  }

  if (!ACTION_VERBS_REGEX.test(lower)) {
    return null;
  }

  // 5. Fast Route Navigation across every Froggie screen
  const routeTargets: Array<{ pattern: RegExp; destination: string; label: string; reply: string }> = [
    {
      pattern: /\b(job\s*tracker|jobs|applications?|pipeline)\b/i,
      destination: '/jobs',
      label: 'Open Job Tracker',
      reply: 'Opening your Job Tracker pipeline!',
    },
    {
      pattern: /\b(studio|latex\s*(studio|editor)|resume\s*editor|editor)\b/i,
      destination: '/resume',
      label: 'Open LaTeX Studio',
      reply: 'Opening LaTeX Studio!',
    },
    {
      pattern: /\b(ats(\s*checker)?|jd\s*matcher|score\s*check)\b/i,
      destination: '/ats',
      label: 'Open ATS Checker',
      reply: 'Opening ATS Checker!',
    },
    {
      pattern: /\b(templates?|gallery)\b/i,
      destination: '/templates',
      label: 'Browse Templates',
      reply: 'Opening Templates gallery!',
    },
    {
      pattern: /\b(interviewer|ai\s*interview)\b/i,
      destination: '/interviewer',
      label: 'Open AI Interviewer',
      reply: 'Opening AI Interviewer!',
    },
    {
      pattern: /\b(settings?|preferences?|profile|voice\s*settings?)\b/i,
      destination: '/settings',
      label: 'Open Settings',
      reply: 'Opening Settings!',
    },
    {
      pattern: /\b(dashboard|home|main\s*page)\b/i,
      destination: /\bhome\b/i.test(lower) ? '/' : '/dashboard',
      label: /\bhome\b/i.test(lower) ? 'Open Home' : 'Open Dashboard',
      reply: /\bhome\b/i.test(lower) ? 'Opening Home page!' : 'Opening Dashboard!',
    },
  ];

  for (const target of routeTargets) {
    if (target.pattern.test(lower)) {
      await executeCopilotTool(ctx, 'navigate_app', {
        destination: target.destination,
        documentId: target.destination === '/resume' ? ctx.uiContext?.activeDocumentId : undefined,
        label: target.label,
      });
      return {
        reply: target.reply,
        toolsUsed: ['navigate_app'],
      };
    }
  }

  return null;
}
