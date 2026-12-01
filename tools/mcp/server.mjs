#!/usr/bin/env node
// Brew MCP server (stdio). Lets an agent ask the design system instead of guessing.
// Register in Claude Code:  claude mcp add brew -- node tools/mcp/server.mjs
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { z } from 'zod';
import { loadTokens, findTokens, tokensFor, loadComponents, findComponent, loadRules, loadA11y } from './knowledge.mjs';

const server = new McpServer({ name: 'brew-ds', version: '0.2.0' });
const text = v => ({ content: [{ type: 'text', text: typeof v === 'string' ? v : JSON.stringify(v, null, 2) }] });

server.registerTool('list_tokens', { description: 'List the semantic tokens components may use (Brand + Theme layers), each with its value in every brand × theme and its description. Optional query filters by words, e.g. "ink" or "radius".', inputSchema: { query: z.string().optional() } },
  async ({ query }) => text(query ? findTokens(query) : loadTokens()));

server.registerTool('resolve_tokens', { description: 'Every token fully resolved for one context. Use it to see exactly what a screen gets in, say, rooibos · dark · desktop · ar-rtl.', inputSchema: { brand: z.string().optional(), theme: z.string().optional(), viewport: z.string().optional(), locale: z.string().optional() } },
  async (ctx) => text(tokensFor(ctx)));

server.registerTool('list_components', { description: 'List Brew components with level, purpose and whether they exist in code yet (built) or only in Figma (designed).', inputSchema: {} },
  async () => text(loadComponents().map(c => ({ name: c.name, level: c.level, status: c.flutter?.status, purpose: c.purpose }))));

server.registerTool('get_component', { description: 'Full catalog entry for one component: purpose, notFor, props, slots, tokens, brand and platform notes, text scaling, Figma link. Accepts a name or a need ("on/off setting").', inputSchema: { nameOrNeed: z.string() } },
  async ({ nameOrNeed }) => { const r = findComponent(nameOrNeed); return text(r.length ? r : `No component matches "${nameOrNeed}". Do not build one inline: propose it (AGENTS.md).`); });

server.registerTool('get_rules', { description: 'Composition rules and accessibility baseline, verbatim.', inputSchema: {} },
  async () => text(loadRules() + '\n\n' + loadA11y()));

await server.connect(new StdioServerTransport());
