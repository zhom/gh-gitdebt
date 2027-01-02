# gh gitdebt

A [GitHub CLI](https://cli.github.com) extension that draws the star history of a public repository in the terminal, with its commits, contributors and last commit day. The data comes from [gitdebt.com](https://gitdebt.com).

```text
$ gh gitdebt withastro/astro
withastro/astro

    65k                                                               ▁▂▃▄▅▆▇█
                                                              ▁▁▂▃▄▅▇█████████
                                                    ▁▂▂▃▄▅▆▇▇█████████████████
                                           ▁▂▂▃▄▅▆▇███████████████████████████
                                     ▁▂▃▄▅▇███████████████████████████████████
                               ▁▂▃▄▅▆█████████████████████████████████████████
                          ▁▂▃▅████████████████████████████████████████████████
                        ▅▇████████████████████████████████████████████████████
             ▁▁▂▂▄▄▄▅▆▆▇██████████████████████████████████████████████████████
      0 ▁▁▄▇▇█████████████████████████████████████████████████████████████████
        2021-04-09                                                  2026-12-29

  Stars          65,018
  Commits        494 in the last 90 days, 464 in the 90 before
  Last commit    2026-12-28
  Contributors   1,245
  https://gitdebt.com/withastro/astro
```

## Install

```bash
gh extension install zhom/gh-gitdebt
```

It needs `bash`, `curl` and `awk`. On Windows, Git for Windows has them.

## Commands

| Command | |
| --- | --- |
| `gh gitdebt [OWNER/REPO]` | Star history and repository health |
| `gh gitdebt OWNER/REPO --json` | The daily star series and the health data as JSON. `--interval month` gives one row for each month, and `--from 2026-12-01` starts the series at a day |
| `gh gitdebt web [OWNER/REPO]` | Open the full report in the browser |
| `gh gitdebt readme [OWNER/REPO]` | Print the README block of the star chart, for light and dark themes |
| `gh gitdebt fix` | Repair the README images that no longer load, in this checkout |
| `gh gitdebt instructions` | Guidance for coding agents |

Without `OWNER/REPO`, a command uses the repository of the current directory.

`fix` asks gitdebt which images in the README on GitHub do not load, and changes the address of each one that gitdebt can draw. It does not commit.

The first time somebody asks for a repository, gitdebt reads its stars from GitHub and analyzes its commits. Most take a few seconds, and the command waits for up to 90. After that it shows the stars without the commit figures.

## Data

The extension sends the name of the repository to `api.gitdebt.com`. It sends no GitHub token, and gitdebt needs no account or key. Star counts are the current stargazers on each day, from GitHub's star history. [Privacy](https://gitdebt.com/privacy).

## Star History

<a href="https://gitdebt.com/zhom/gh-gitdebt?ref=readme">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.gitdebt.com/api/repos/zhom/gh-gitdebt/chart.svg?theme=dark&animate=1" />
    <img alt="Cumulative GitHub stars for zhom/gh-gitdebt over time" src="https://api.gitdebt.com/api/repos/zhom/gh-gitdebt/chart.svg?theme=light&animate=1" />
  </picture>
</a>

## Contributors

<a href="https://gitdebt.com/zhom/gh-gitdebt?ref=readme">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.gitdebt.com/api/repos/zhom/gh-gitdebt/stats/contributors.svg?theme=dark&animate=1" />
    <img alt="Everyone who has landed commits in zhom/gh-gitdebt, ranked by commit count" src="https://api.gitdebt.com/api/repos/zhom/gh-gitdebt/stats/contributors.svg?theme=light&animate=1" />
  </picture>
</a>

## License

[MIT](LICENSE)
