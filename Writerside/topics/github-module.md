# GitHub Module

GitHub operations with short commands. Alias: `github`.

## Commands

```bash
bytebabe gh clone username/repo
bytebabe gh create my-new-repo
bytebabe gh commit
bytebabe gh push
bytebabe gh pull
bytebabe gh branch
bytebabe gh branches
bytebabe gh checkout
bytebabe gh pr "My feature" main
bytebabe gh prs
bytebabe gh merge
bytebabe gh status
bytebabe gh create-template
bytebabe gh setup-actions
bytebabe gh protect-branch
bytebabe gh release
bytebabe gh issues
bytebabe gh issue-create
bytebabe gh pages
bytebabe gh clone-all
bytebabe gh help

bytebabe github prs
```

## Notes

- `gh pr <title> [base]` defaults to `main`/`master` when no base is given.
- `gh prs` lists and filters pull requests.
- `gh setup-actions` installs workflow templates in the current repository.
