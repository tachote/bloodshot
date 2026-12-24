This is a Blood workspace: `app` is the command-line tool, `pkg/*` are packages others install on
their own, `examples/*` show them together.

- Run `blood guide` for syntax and laws, `blood guide std` for the standard library, `blood guide list` for all topics.
- Run `blood check` and `blood test` after every edit.
- Nothing in `pkg/` may depend on `app`. A package used only by tests goes in `test_deps`.
- `pkg/jetbrains_mono/data*.blood` and `app/icon_font_data.blood` come from `python3 tools/embed_fonts.py`.
- `skills/bloodshot/SKILL.md` comes from `bin/bloodshot --print-skill`. Build and regenerate it after changing `app/home.blood`.
- The command line follows https://axi.md: answers and errors go to standard output through `Reply`, and the exit status is 0, 1 or 2.
- Code in a package's README must compile.
