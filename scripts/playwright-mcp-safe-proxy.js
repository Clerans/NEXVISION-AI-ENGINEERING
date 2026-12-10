#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');
const { spawn, spawnSync } = require('child_process');
const readline = require('readline');

/**
 * Minimal allowlist of environment variables forwarded to the upstream child process
 * (SEC-FIND-01 remediation). Prevents leaking parent tokens, API keys, or credentials.
 */
const ALLOWED_ENV_KEYS = [
  'PATH',
  'Path',
  'PATHEXT',
  'SystemRoot',
  'WINDIR',
  'COMSPEC',
  'ComSpec',
  'LOCALAPPDATA',
  'APPDATA',
  'USERPROFILE',
  'HOME',
  'TEMP',
  'TMP',
  'TMPDIR',
  'PLAYWRIGHT_BROWSERS_PATH',
  'npm_config_cache',
  'HTTP_PROXY',
  'HTTPS_PROXY',
  'NO_PROXY',
  'http_proxy',
  'https_proxy',
  'no_proxy',
  'NO_COLOR',
  'FORCE_COLOR'
];

function buildSanitizedEnv(sourceEnv = process.env) {
  const clean = {};
  for (const key of ALLOWED_ENV_KEYS) {
    if (Object.prototype.hasOwnProperty.call(sourceEnv, key) && typeof sourceEnv[key] === 'string' && sourceEnv[key].length > 0) {
      clean[key] = sourceEnv[key];
    }
  }
  const hasPath = Boolean(clean.PATH || clean.Path);
  if (!hasPath) {
    throw new Error('Required PATH environment variable is missing from process environment (fail-closed)');
  }
  if (process.platform === 'win32' && !clean.SystemRoot && !clean.WINDIR) {
    throw new Error('Required SystemRoot/WINDIR environment variable is missing on Windows (fail-closed)');
  }
  return clean;
}

function isReadableFile(filePath) {
  if (!filePath || typeof filePath !== 'string') return false;
  try {
    const st = fs.statSync(filePath);
    if (!st.isFile()) return false;
    fs.accessSync(filePath, fs.constants.R_OK);
    return true;
  } catch {
    return false;
  }
}

function findNpxCliScript(options = {}) {
  const execPath = options.execPath || process.execPath;
  const env = options.env || process.env;
  const execDir = path.dirname(execPath);
  const candidates = [
    path.join(execDir, 'node_modules', 'npm', 'bin', 'npx-cli.js'),
    path.join(execDir, '..', 'lib', 'node_modules', 'npm', 'bin', 'npx-cli.js')
  ];

  const pathEnv = env.PATH || env.Path || '';
  for (const entry of pathEnv.split(path.delimiter).filter(Boolean)) {
    candidates.push(path.join(entry, 'node_modules', 'npm', 'bin', 'npx-cli.js'));
  }

  for (const candidate of candidates) {
    if (isReadableFile(candidate)) {
      return candidate;
    }
  }
  return null;
}

function resolveUpstreamCommand(opts, options = {}) {
  const execPath = options.execPath || process.execPath;
  if (opts.upstreamScript) {
    return { cmd: execPath, args: [opts.upstreamScript], shell: false };
  }
  if (opts.upstreamCmd) {
    return { cmd: opts.upstreamCmd, args: opts.upstreamArgs || [], shell: false };
  }
  const versionPart = opts.pkg.split('@').pop();
  const cachedCli = options.skipCache ? null : findCachedPlaywrightCli(versionPart);
  if (cachedCli && isReadableFile(cachedCli)) {
    return { cmd: execPath, args: [cachedCli], shell: false };
  }
  const npxCli = findNpxCliScript({ execPath, env: options.env || process.env });
  if (!npxCli) {
    throw new Error('Fail-closed: unable to locate a readable npx-cli.js for direct Node.js execution (shell fallback is disabled)');
  }
  return { cmd: execPath, args: [npxCli, '-y', opts.pkg], shell: false };
}

/**
 * Explicit allowlist of safe Playwright MCP browser automation tools.
 * Any tool not in this set (including browser_run_code_unsafe and any
 * future/unknown tools) is stripped from tools/list and denied fail-closed
 * on tools/call.
 */
const ALLOWED_TOOLS = new Set([
  'browser_close',
  'browser_resize',
  'browser_console_messages',
  'browser_handle_dialog',
  'browser_emulate_media',
  'browser_evaluate',
  'browser_file_upload',
  'browser_drop',
  'browser_find',
  'browser_fill_form',
  'browser_press_key',
  'browser_type',
  'browser_navigate',
  'browser_navigate_back',
  'browser_network_requests',
  'browser_network_request',
  'browser_take_screenshot',
  'browser_snapshot',
  'browser_click',
  'browser_drag',
  'browser_hover',
  'browser_select_option',
  'browser_tabs',
  'browser_wait_for'
]);

const PKG_SPEC_RE = /^@playwright\/mcp@[a-zA-Z0-9._-]+$/;

function parseArgs(argv) {
  const opts = {
    pkg: '@playwright/mcp@0.0.82',
    upstreamCmd: null,
    upstreamArgs: null,
    upstreamScript: null,
    printAllowlist: false
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--pkg' && i + 1 < argv.length) {
      opts.pkg = argv[++i];
    } else if (a === '--upstream-script' && i + 1 < argv.length) {
      opts.upstreamScript = argv[++i];
    } else if (a === '--upstream-cmd' && i + 1 < argv.length) {
      opts.upstreamCmd = argv[++i];
    } else if (a === '--upstream-args-json' && i + 1 < argv.length) {
      opts.upstreamArgs = JSON.parse(argv[++i]);
      if (!Array.isArray(opts.upstreamArgs) || !opts.upstreamArgs.every((x) => typeof x === 'string')) {
        throw new Error('--upstream-args-json must be a JSON array of strings');
      }
    } else if (a === '--print-allowlist') {
      opts.printAllowlist = true;
    } else {
      throw new Error(`Unsupported proxy argument: ${a}`);
    }
  }
  if (!PKG_SPEC_RE.test(opts.pkg)) {
    throw new Error(`Invalid Playwright package specification: ${opts.pkg}`);
  }
  return opts;
}

function findCachedPlaywrightCli(expectedVersion) {
  const localAppData = process.env.LOCALAPPDATA;
  if (!localAppData) return null;
  const npxCache = path.join(localAppData, 'npm-cache', '_npx');
  if (!fs.existsSync(npxCache)) return null;
  let dirs = [];
  try {
    dirs = fs.readdirSync(npxCache, { withFileTypes: true }).filter((d) => d.isDirectory());
  } catch {
    return null;
  }
  for (const d of dirs) {
    const pkgJson = path.join(npxCache, d.name, 'node_modules', '@playwright', 'mcp', 'package.json');
    const cliJs = path.join(npxCache, d.name, 'node_modules', '@playwright', 'mcp', 'cli.js');
    if (fs.existsSync(pkgJson) && fs.existsSync(cliJs)) {
      try {
        const meta = JSON.parse(fs.readFileSync(pkgJson, 'utf8'));
        if (expectedVersion === 'latest' || meta.version === expectedVersion) {
          return cliJs;
        }
      } catch {
        // Ignore corrupt cache metadata
      }
    }
  }
  return null;
}

function sendJsonRpc(obj) {
  process.stdout.write(JSON.stringify(obj) + '\n');
}

function makeErrorResponse(id, code, message, data) {
  const err = { code, message };
  if (data !== undefined) err.data = data;
  return { jsonrpc: '2.0', id: id !== undefined ? id : null, error: err };
}

function main() {
  let opts;
  try {
    opts = parseArgs(process.argv.slice(2));
  } catch (err) {
    process.stderr.write(`[playwright-mcp-safe-proxy] Configuration error: ${err.message}\n`);
    process.exit(2);
  }

  if (opts.printAllowlist) {
    process.stdout.write(JSON.stringify(Array.from(ALLOWED_TOOLS).sort(), null, 2) + '\n');
    process.exit(0);
  }

  let spawnSpec;
  try {
    spawnSpec = resolveUpstreamCommand(opts);
  } catch (err) {
    process.stderr.write(`[playwright-mcp-safe-proxy] ${err.message}\n`);
    process.exit(2);
  }

  let childEnv;
  try {
    childEnv = buildSanitizedEnv(process.env);
  } catch (err) {
    process.stderr.write(`[playwright-mcp-safe-proxy] Environment error: ${err.message}\n`);
    process.exit(2);
  }

  const child = spawn(spawnSpec.cmd, spawnSpec.args, {
    stdio: ['pipe', 'pipe', 'pipe'],
    shell: false,
    windowsHide: true,
    env: childEnv
  });

  const pendingMethods = new Map();
  let childExited = false;
  let childExitCode = 0;
  let childExitSignal = null;
  let stdoutClosed = false;
  let cleanupStarted = false;
  let forceKillTimer = null;

  function forceKillChildTree() {
    if (childExited || !child.pid) return;
    if (process.platform === 'win32') {
      try {
        spawnSync('taskkill.exe', ['/PID', String(child.pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });
      } catch {
        // Fallback below
      }
    }
    try {
      if (!childExited) child.kill('SIGKILL');
    } catch {
      // Ignore already-exited child
    }
  }

  function initiateGracefulShutdown(signalName) {
    if (cleanupStarted || childExited) return;
    cleanupStarted = true;
    try {
      child.stdin.end();
    } catch {
      // Ignore closed stdin
    }
    if (signalName && process.platform !== 'win32') {
      try { child.kill(signalName); } catch { /* ignore */ }
    }
    forceKillTimer = setTimeout(() => {
      forceKillChildTree();
    }, 1500);
    if (forceKillTimer.unref) forceKillTimer.unref();
  }

  process.on('SIGINT', () => initiateGracefulShutdown('SIGINT'));
  process.on('SIGTERM', () => initiateGracefulShutdown('SIGTERM'));

  function maybeExit() {
    if (!childExited || !stdoutClosed) return;
    if (forceKillTimer) {
      clearTimeout(forceKillTimer);
      forceKillTimer = null;
    }
    if (childExitSignal) {
      process.stderr.write(`[playwright-mcp-safe-proxy] Upstream terminated by signal ${childExitSignal}\n`);
      process.exit(1);
    }
    process.exit(childExitCode === null ? 0 : childExitCode);
  }

  child.stderr.on('data', (chunk) => {
    process.stderr.write(chunk);
  });

  child.on('error', (err) => {
    process.stderr.write(`[playwright-mcp-safe-proxy] Upstream spawn error: ${err.message}\n`);
    process.exit(1);
  });

  child.on('exit', (code, signal) => {
    childExited = true;
    childExitCode = code;
    childExitSignal = signal;
    maybeExit();
  });

  const rlOut = readline.createInterface({ input: child.stdout, crlfDelay: Infinity });
  rlOut.on('close', () => {
    stdoutClosed = true;
    maybeExit();
  });
  rlOut.on('line', (line) => {
    if (!line || !line.trim()) return;
    let msg;
    try {
      msg = JSON.parse(line);
    } catch {
      // Fail closed on non-JSON upstream output: log to stderr, never emit corrupt JSON-RPC
      process.stderr.write('[playwright-mcp-safe-proxy] Dropped invalid JSON line from upstream\n');
      return;
    }

    const reqIdKey = msg.id !== undefined && msg.id !== null ? String(msg.id) : null;
    const method = reqIdKey && pendingMethods.has(reqIdKey) ? pendingMethods.get(reqIdKey) : null;
    if (reqIdKey) pendingMethods.delete(reqIdKey);

    if (method === 'tools/list' && msg.result !== undefined) {
      if (!msg.result || !Array.isArray(msg.result.tools)) {
        sendJsonRpc(makeErrorResponse(msg.id, -32603, 'Upstream tools/list response failed fail-closed policy validation'));
        return;
      }
      msg.result.tools = msg.result.tools.filter((t) => {
        if (!t || typeof t !== 'object' || typeof t.name !== 'string') return false;
        return ALLOWED_TOOLS.has(t.name);
      });
    }

    sendJsonRpc(msg);
  });

  const rlIn = readline.createInterface({ input: process.stdin, crlfDelay: Infinity });
  rlIn.on('line', (line) => {
    if (!line || !line.trim()) return;
    let req;
    try {
      req = JSON.parse(line);
    } catch {
      sendJsonRpc(makeErrorResponse(null, -32700, 'Parse error'));
      return;
    }

    if (!req || typeof req !== 'object' || req.jsonrpc !== '2.0' || typeof req.method !== 'string') {
      sendJsonRpc(makeErrorResponse(req ? req.id : null, -32600, 'Invalid JSON-RPC request'));
      return;
    }

    if (req.method === 'tools/call') {
      const toolName = req.params && typeof req.params === 'object' ? req.params.name : null;
      if (typeof toolName !== 'string' || !toolName.trim()) {
        if (req.id !== undefined) {
          sendJsonRpc(makeErrorResponse(req.id, -32602, 'Invalid params: tools/call requires string params.name (fail-closed)'));
        }
        return;
      }
      if (!ALLOWED_TOOLS.has(toolName)) {
        if (req.id !== undefined) {
          sendJsonRpc(makeErrorResponse(
            req.id,
            -32601,
            `Tool '${toolName}' is denied by Antigravity MCP explicit allowlist policy (SEC-EXC-01 mitigation).`
          ));
        }
        return;
      }
    }

    if (req.id !== undefined && req.id !== null) {
      pendingMethods.set(String(req.id), req.method);
    }
    child.stdin.write(JSON.stringify(req) + '\n');
  });

  rlIn.on('close', () => {
    initiateGracefulShutdown(null);
  });
}

if (require.main === module) {
  main();
}

module.exports = { ALLOWED_TOOLS, ALLOWED_ENV_KEYS, buildSanitizedEnv, findNpxCliScript, resolveUpstreamCommand, parseArgs };

