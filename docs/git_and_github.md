# Git and GitHub: the daily workflow

```bash
git clone <url>                 # get a copy
git switch -c feature/new-test  # work on a branch, not on main
git status                      # what changed
git diff                        # review before staging
git add R/estimators.R          # stage deliberately, file by file
git commit -m "Add clustered standard errors"
git push -u origin feature/new-test
```

Then open a pull request, let the automated tests run, review the diff and merge.

## Habits that prevent problems
- One logical change per commit, with a message that says what and why.
- Never commit credentials, personal data or large raw data: list them in `.gitignore`.
  A secret that was pushed must be revoked, since deleting the file does not remove it from history.
- `git pull --rebase` before pushing to a shared branch.
- `git restore <file>` discards uncommitted changes; `git revert <commit>` undoes a published
  commit without rewriting history.
