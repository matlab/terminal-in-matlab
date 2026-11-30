# Terminal in MATLAB

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=matlab/terminal-in-matlab&file=toolbox/doc/Install.m) &nbsp; [![Download Latest](https://img.shields.io/github/v/release/matlab/terminal-in-matlab?label=Download%20Latest&logo=github)](https://github.com/matlab/terminal-in-matlab/releases/latest/download/Terminal.mltbx) &nbsp; ![GitHub Downloads](https://img.shields.io/github/downloads/matlab/terminal-in-matlab/total?label=Downloads&logo=github&color=blue)


Run a terminal in MATLAB®. Use the terminal to run command-line interface tools such as AI coding agents, `git`, and `docker` without leaving the MATLAB desktop.

![Terminal in MATLAB](https://raw.githubusercontent.com/matlab/terminal-in-matlab/main/images/terminal.png)

## Table of Contents

- [Get Started](#get-started)
- [Use Terminal in Simulink](#use-terminal-in-simulink)
- [Additional Terminal Commands](#additional-terminal-commands)
- [Use AI Agents in Terminal](#use-ai-agents-in-terminal)
- [Uninstall](#uninstall)
- [Set Up AI Agents](#set-up-ai-agents) *(deprecated)*
- [Licensing](#licensing)
- [Contact Support](#contact-support)

## Get Started

You require MATLAB R2024b or later.

### 1. Install Terminal

Choose **one** of these options and run its commands in MATLAB:

- **Option A: Install from File Exchange (R2026b or later)**
  ```matlab
  mpminstall("terminal_in_matlab")
  ```
  For more information, see [mpminstall](https://www.mathworks.com/help/matlab/ref/mpminstall.html).

- **Option B: Download and install automatically (requires internet access)**
  ```matlab
  run(websave([tempname(tempdir),'.m'], 'https://raw.githubusercontent.com/matlab/terminal-in-matlab/refs/heads/main/toolbox/doc/Install.m'))
  ```

- **Option C: Download and install manually**
  1. Download [Terminal.mltbx](https://github.com/matlab/terminal-in-matlab/releases/latest/download/Terminal.mltbx).
  2. Install the toolbox using the full path to the downloaded file. Replace the example path with the location of your download:
     ```matlab
     % R2026b or later
     mpminstall("C:\Users\yourname\Downloads\Terminal.mltbx")

     % R2024b to R2026a
     matlab.addons.install("C:\Users\yourname\Downloads\Terminal.mltbx")
     ```

### 2. Open a Terminal

```matlab
% Open a docked terminal
t = terminal();
```

## Use Terminal in Simulink

Dock a terminal directly into the Simulink® editor as a right-side panel. This gives you command-line access alongside your model without switching windows.

![Terminal docked in the Simulink editor](https://raw.githubusercontent.com/matlab/terminal-in-matlab/main/images/simulink-terminal.png)

```matlab
% Dock terminal in the most recently active Simulink editor
t = terminal(Place="simulink");

% Target a specific model by name
t = terminal(Model="myController");

% Customize the panel title
t = terminal(Place="simulink", Name="Build");
```

Requirements:
- Simulink must be installed and a model must be open before running the command.
- The terminal panel appears in the right dock of the Simulink editor.

## Additional Terminal Commands

You can use these additional commands with your terminal.

| Description                    | Command                                                                                           |
| ------------------------------ | ------------------------------------------------------------------------------------------------- |
| Copy                           | `Ctrl` + `Shift` + `C`                                                                            |
| Paste                          | `Ctrl` + `Shift` + `V`                                                                            |
| Update terminal                | terminal.update()                                                                                 |
| Uninstall terminal             | `terminal.uninstall()`                                                                            |
| Open with a custom title       | `t = terminal(Name="Build");`                                                                     |
| Open in a floating window      | `t = terminal(WindowStyle="normal");`                                                             |
| Open with a specific shell     | Linux/macOS: `t = terminal(Shell="zsh");`<br><br>Windows: `t = terminal(Shell="powershell.exe");` |
| Run a command on startup       | `t = terminal(StartupCommand="whoami");`                                                          |
| Set a default startup command  | `terminal.setDefaultStartupCommand("hostname");` (clear with `""`; skip once with `StartupCommand=""`) |
| Dock in Simulink editor        | `t = terminal(Place="simulink");`                                                                 |
| Dock in a specific model       | `t = terminal(Model="myModel");`                                                                  |
| Query where terminal is docked | `t.Place`                                                                                         |
| Customize terminal color theme | For instructions, see [Customize Terminal Theme (GitHub)](https://github.com/matlab/terminal-in-matlab/blob/main/docs/customize-terminal-theme.md)      |
| List all running terminals     | `terminal.list()`                                                                                 |
| Close all running terminals    | `terminal.closeAll()` — `close all` and `close all force` leave terminal windows open             |
| Close a single terminal        | `delete(t);` or `exit`                                                                            |
| Query the shell in use         | `t.Shell`                                                                                         |
| Check the installed version    | `terminal.version()`                                                                              |

> [!TIP]
> Codex runs in the terminal's alternate screen by default, which hides the scrollbar and scrollback history. To keep scrollback, start Codex with `codex --no-alt-screen`, for example as your default: `terminal.setDefaultStartupCommand("codex --no-alt-screen")`.

## Use AI Agents in Terminal

Run AI coding agents such as Claude Code, OpenAI Codex, or GitHub Copilot CLI inside Terminal and let them work with the MATLAB session the terminal is running in.

1. Set up your agent, the [MATLAB MCP Server (GitHub)](https://github.com/matlab/matlab-mcp-server), and the MATLAB and Simulink Agentic Toolkits with the [Agentic Toolkit Installer (GitHub)](https://github.com/matlab/agentic-toolkit-installer).
2. Start the agent from a Terminal window, for example `claude` or `codex`. To start it in every new terminal, run `terminal.setDefaultStartupCommand("claude")`.

### How agents connect to this MATLAB session

Every shell that Terminal starts has the environment variable `MW_MCP_SERVER_MATLAB_SESSION_CONNECTION_DETAILS` set. It holds the connection details (port, API key, certificate, and base path) of the MATLAB session that opened the terminal. When an agent launches the MATLAB MCP Server from that shell, the server reads this variable and connects to this MATLAB session instead of starting a new MATLAB.

For this to work, the agent must pass the variable through to the MCP server:

- **Claude Code** and **GitHub Copilot CLI** pass their environment to MCP servers, so no extra configuration is needed.
- **OpenAI Codex** passes only the variables listed for each MCP server. Make sure the MATLAB entry in `~/.codex/config.toml` lists the variable (on Windows, also list `WINDIR`):
  ```toml
  [mcp_servers.matlab]
    command = "/path/to/matlab-mcp-server"
    env_vars = ["MW_MCP_SERVER_MATLAB_SESSION_CONNECTION_DETAILS"]
  ```
  An MCP server registered without this setting (for example, with a bare `codex mcp add`) starts a separate MATLAB session.

> [!NOTE]
> The variable contains the API key of your MATLAB session. Terminal sets it only for processes started from the terminal. Do not copy it into configuration files or share it.

## Uninstall

To remove Terminal and all artifacts it created:

```matlab
terminal.uninstall()
```

Unlike calling `matlab.addons.uninstall` or `mpmuninstall` directly, `terminal.uninstall()` first closes all open terminal windows, deletes Terminal's timers, and removes saved preferences. It then uninstalls the toolbox.

### Set Up AI Agents

> [!WARNING]
> The following APIs are deprecated and will be removed in a future release. Use the [Agentic Toolkit Installer (GitHub)](https://github.com/matlab/agentic-toolkit-installer) instead; see [Use AI Agents in Terminal](#use-ai-agents-in-terminal).


To use AI agents in the MATLAB terminal, you can use a wizard which sets up for you:

- an AI agent such as Claude Code, GitHub Copilot, OpenAI Codex, Gemini, or Amp.
- the [MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server)
- skills to help your AI agent use MATLAB and Simulink, from [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) and [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit)

Run the wizard:

```matlab
% Interactive wizard (first run)
t = terminal(Agentic=true);
```

You can also programmatically specify your agent and toolkits.

```
t = terminal(Agent="claude");
t = terminal(Agent="copilot");
t = terminal(Agent="codex");
t = terminal(Agent="gemini", Toolkits=["matlab","simulink"]);
```

To change your options later on, run `terminal.resetAgentOptions` and re-run interactive wizard.

For more information about using the AI setup process, see [Using the Terminal AI Setup (GitHub)](https://github.com/matlab/terminal-in-matlab/blob/main/docs/terminal-ai-setup.md).

### Upgrading from v0.2.0 to v0.3.0

> [!IMPORTANT]
> The `matlab-mcp-core-server` binary has been replaced by `matlab-mcp-server` from [matlab/matlab-mcp-server](https://github.com/matlab/matlab-mcp-server). If you used `terminal(Agentic=true)` with v0.2.0, re-register your AI agent so its configuration points to the new binary:
>
> ```matlab
> terminal.resetAgentOptions()
> terminal(Agentic=true)
> ```
>
> This downloads the new MCP server binary and rewrites your agent's configuration files (e.g., `.claude.json`, Copilot settings, Codex config) with the updated path.


## Licensing

The license is available in the [LICENSE.md](https://github.com/matlab/terminal-in-matlab/blob/main/LICENSE.md) file in this GitHub repository.

## Contact Support

MathWorks encourages you to use this repository and provide feedback. To request technical support or submit an enhancement request, [create a GitHub issue](https://github.com/matlab/terminal-in-matlab/issues) or contact [MathWorks Technical Support](https://www.mathworks.com/support/contact_us.html).

---

Copyright 2026 The MathWorks, Inc.

---
