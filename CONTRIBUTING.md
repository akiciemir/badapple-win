# Contributing

1. Fork the repository and create a branch from `main`.
2. Make the change. Keep it small and focused.
3. Run the checks before committing:

   ```powershell
   Invoke-ScriptAnalyzer -Path . -Recurse
   ```

   Then run `install.ps1` and `install.ps1 -Uninstall` once on a test machine or VM.

4. Keep the installer to one line for the user: no extra prompts.
5. Keep `README.md` (English) and `README.tr.md` (Turkish) in step.
6. Use [Conventional Commits](https://www.conventionalcommits.org/) for commit messages, for example `fix: handle an empty config file`.
7. Open a pull request that says what changed and why.

By contributing, you agree that your contribution is licensed under MIT.
