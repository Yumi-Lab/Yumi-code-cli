# yumi-code

yumi-code is an AI coding agent for your terminal. It reads your project, edits files, runs commands and works through
a task with you, on the model you choose. It is a single static binary with no runtime to install, and it sends no
usage statistics.

It is compatible with everything:

- **API keys**: Claude (Anthropic), OpenAI, Z.ai GLM, DeepSeek, Kimi;
- **any OpenAI-compatible provider**, added in a few clicks with `yumi-code providers`;
- **local models** (Ollama, LM Studio, llama.cpp, vLLM…), through their OpenAI-compatible endpoint;
- **Yumi models**, served to your Yumi account;
- coming soon: the **ChatGPT subscription**, the **OpenAI Responses** format, and the **Claude subscription** through
  a local gateway built into the same binary.

A Yumi account is required to start an agent, whatever the provider: the first launch in a terminal signs you in
through your browser (`yumi-code account login`), and a server, a CI job or a container sets `YUMI_ACCOUNT_KEY`.

## Install

macOS and Linux (amd64, arm64, armhf):

```sh
curl -fsSL https://raw.githubusercontent.com/Yumi-Lab/Yumi-code-cli/main/install.sh | sh
```

The script downloads the binary for your platform from the latest release, checks it against the release's
`SHA256SUMS`, and installs it as `yumi-code` (in `/usr/local/bin`, or `~/.local/bin`). Windows (amd64) is an
experimental build: download `yumi-code-windows-amd64.exe` from the
[releases](https://github.com/Yumi-Lab/Yumi-code-cli/releases) page.

## Use

```sh
cd your-project
yumi-code                       # interactive session
yumi-code -p "explain this repo" # one answer, then exit
yumi-code --model deepseek:deepseek-chat
yumi-code models                # the providers you declared, and their models
yumi-code providers             # add or edit a provider in your browser
yumi-code --help
```

## Add a provider

```sh
yumi-code providers
```

This opens a local page in your browser (served on `127.0.0.1:6633`, reachable from this machine only, behind a
session token). Add a provider with its base URL and key, let the page discover the models it serves, tick the ones
you want, and test the key. Everything is written to `~/.yumi/config.env`; nothing is recompiled, and the next
`yumi-code` session offers the new models.

Options: `--addr 127.0.0.1:<port>` to serve on another port, `--no-open` to only print the address (with its token)
instead of opening the browser (on a remote machine, forward the port over SSH).

## Add a model by hand

Each provider is one or two settings. Put them in your environment, or in `~/.yumi/config.env` (one `NAME=value` per
line), which yumi-code reads at start. The providers page writes the same settings.

### Claude (Anthropic API key)

```sh
export ANTHROPIC_API_KEY=sk-ant-...
yumi-code
```

The requests use Anthropic's official Messages format. Claude subscriptions (Pro, Max): coming soon, through a local
gateway built into the same binary.

### OpenAI

```sh
YUMI_PROVIDER_OPENAI_BASE_URL=https://api.openai.com/v1
YUMI_PROVIDER_OPENAI_API_KEY=sk-...
YUMI_PROVIDER_OPENAI_MODELS=gpt-5
```

Then `yumi-code --model openai:gpt-5`.

### Z.ai (GLM)

As an OpenAI-compatible provider:

```sh
YUMI_PROVIDER_ZAI_BASE_URL=https://api.z.ai/api/paas/v4
YUMI_PROVIDER_ZAI_API_KEY=...
YUMI_PROVIDER_ZAI_MODELS=glm-4.6
```

Then `yumi-code --model zai:glm-4.6`. Z.ai also serves the Anthropic format: `ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic`
with `ANTHROPIC_AUTH_TOKEN=<your key>`.

### DeepSeek

```sh
YUMI_PROVIDER_DEEPSEEK_BASE_URL=https://api.deepseek.com/v1
YUMI_PROVIDER_DEEPSEEK_API_KEY=sk-...
YUMI_PROVIDER_DEEPSEEK_MODELS=deepseek-chat,deepseek-reasoner
```

Then `yumi-code --model deepseek:deepseek-chat`.

### Kimi

```sh
export KIMI_API_KEY=sk-...        # Moonshot pay-per-use
# or
export KIMI_CODE_API_KEY=sk-...   # Kimi For Coding subscription
```

Then `yumi-code --model kimi-k3`.

### Yumi

```sh
YUMI_PROVIDER_YUMI_API_KEY=...
```

Then `yumi-code models --refresh yumi` lists the models your Yumi account serves, and `yumi-code --model yumi:<model>`
uses one.

### Local models

Any local server that speaks the OpenAI format is a provider. For Ollama:

```sh
YUMI_PROVIDER_OLLAMA_BASE_URL=http://localhost:11434/v1
YUMI_PROVIDER_OLLAMA_MODELS=qwen3-coder
```

Then `yumi-code --model ollama:qwen3-coder`. A local server needs no key.

### Any OpenAI-compatible endpoint

`YUMI_PROVIDER_<NAME>_BASE_URL`, `YUMI_PROVIDER_<NAME>_API_KEY` and `YUMI_PROVIDER_<NAME>_MODELS` declare a provider
named `<name>` (lower case, digits and underscores); its models are `<name>:<model>`. `yumi-code models --refresh`
asks each endpoint what it serves.

## Licence

The yumi-code binary is free for noncommercial use under the PolyForm Noncommercial License 1.0.0. For any commercial
use, contact Yumi Lab through https://yumi-lab.ai for an offer. See [LICENSE.md](LICENSE.md). The Yumi Code app, its web interface, is
open source under the MIT License, the licence of DeepSeek Harness, from which it started.
