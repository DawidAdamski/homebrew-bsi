# homebrew-bsi

Homebrew tap for [**bsi**](https://github.com/DawidAdamski/bullshitinstallation) —
review and verify install scripts instead of piping them into a shell.

```sh
brew install DawidAdamski/bsi/bsi
```

Or explicitly:

```sh
brew tap DawidAdamski/bsi
brew install bsi
```

Then:

```sh
bsi audit 'curl -LsSf https://astral.sh/uv/install.sh | sh'
```
