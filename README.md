# Disclaimer

This project was developed with the help of AI. Use it at your own risk. The author is not responsible for any issues, damages, data loss, or unexpected behavior caused by using this plugin.

# zsh-package-json-scripts

Oh My Zsh plugin that completes scripts from the nearest relevant `package.json`.

Type a package manager command and press `<TAB>`:

```zsh
yarn <TAB>
```

If the current directory has this `package.json`:

```json
{
  "scripts": {
    "android": "react-native run-android",
    "ios": "react-native run-ios",
    "test": "vitest"
  }
}
```

The completion menu suggests:

```zsh
run android
run ios
run test
```

It also completes script names after `run`:

```zsh
yarn run <TAB>
npm run <TAB>
pnpm run <TAB>
bun run <TAB>
```

## Supported Commands

- `yarn`
- `npm`
- `pnpm`
- `bun`

## Requirements

- zsh
- Oh My Zsh
- Node.js, used to parse `package.json`

If Node.js is unavailable, the plugin exits quietly and falls back to normal shell completion.

## Installation

Clone this repository into your Oh My Zsh custom plugins directory:

```zsh
git clone https://github.com/YOUR_USERNAME/zsh-package-json-scripts.git \
  "$ZSH_CUSTOM/plugins/zsh-package-json-scripts"
```

Add the plugin to `~/.zshrc`:

```zsh
plugins=(
  git
  zsh-package-json-scripts
)
```

Reload your shell:

```zsh
source ~/.zshrc
```

Replace `YOUR_USERNAME` with your GitHub username after publishing the repository.

## Options

Set options before `source $ZSH/oh-my-zsh.sh` in `~/.zshrc`.

Search only the current directory by default:

```zsh
export PJS_SEARCH_UPWARD=0
```

Search parent directories until a `package.json` is found:

```zsh
export PJS_SEARCH_UPWARD=1
```

Disable `run <script>` suggestions:

```zsh
export PJS_ENABLE_RUN_PAIR=0
```

Enable direct Yarn script suggestions, such as `yarn android`:

```zsh
export PJS_ENABLE_DIRECT_YARN=1
```

## Behavior

By default, the plugin only reads `package.json` in the current working directory. This keeps completions predictable in nested folders.

Script results are cached by file path and modification time, so repeated completions are fast while still updating after `package.json` changes.

## Development

Run a syntax check:

```zsh
zsh -n zsh-package-json-scripts.plugin.zsh
```

Run the sample parser check:

```zsh
cd examples
zsh -fc 'autoload -Uz compinit; compinit; source ../zsh-package-json-scripts.plugin.zsh; __pjs_load_scripts; print -rl -- ${__PJS_CACHE_LINES[@]}'
```

## License

MIT
